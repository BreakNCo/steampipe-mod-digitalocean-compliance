# DigitalOcean Compliance Mod

Security checks for DigitalOcean, written for [Powerpipe](https://powerpipe.io) and the
[`turbot/digitalocean`](https://hub.steampipe.io/plugins/turbot/digitalocean) Steampipe plugin.
Maintained by Packets. This project is independent and is not affiliated with or endorsed by
DigitalOcean, Turbot, the AICPA, ISO or IEC.

## Checks

| Service           | Check                                       | Severity | SOC 2        | ISO/IEC 27001:2022 |
| ----------------- | ------------------------------------------- | -------- | ------------ | ------------------ |
| Firewalls         | SSH and RDP are closed to the internet      | critical | CC6.6        | A.8.20             |
| Firewalls         | Database ports are closed to the internet   | critical | CC6.6        | A.8.20             |
| Droplets          | Public Droplets sit behind a cloud firewall | high     | CC6.6        | A.8.20             |
| Droplets          | Droplet backups are enabled                 | medium   | A1.2         | A.8.13             |
| Droplets          | Droplet monitoring is enabled               | low      | CC7.2        | A.8.16             |
| Managed databases | Databases accept only trusted sources       | high     | CC6.1, CC6.6 | A.5.15, A.8.20     |
| Managed databases | Database connections use SSL                | high     | CC6.7        | A.8.24             |
| Managed databases | Databases have a standby node               | low      | A1.2         | A.8.14             |
| Kubernetes        | Kubernetes clusters upgrade automatically   | medium   | CC7.1        | A.8.8              |
| Load balancers    | Load balancers enforce HTTPS                | high     | CC6.7        | A.8.24             |
| Account and keys  | The account is active and verified          | low      | CC6.1        | A.5.16             |
| Account and keys  | Stored SSH keys are strong                  | medium   | CC6.1        | A.5.17, A.8.24     |
| Monitoring        | At least one alert policy is enabled        | medium   | CC7.2        | A.8.16             |

The framework references show where a check can serve as supporting evidence. The mapping and
all wording are our own judgement. Passing these checks does not make anyone compliant or
certified.

### What it does not check

Team two-factor enforcement, member access reviews, Spaces bucket access, Kubernetes high
availability and control plane firewalls are not available through the plugin tables.

### Known limits

These come from what the `turbot/digitalocean` 1.3.0 plugin returns.

- **Firewall Deny rules are reported as open.** The plugin does not return a rule's action, so the
  two firewall port checks treat a Deny rule from any address like an Allow rule.
- **Alert rules created in DigitalOcean Insights are not visible.** The plugin reads only alert
  policies from the older Monitoring API. When it finds none enabled, the check reports `info`,
  and you need to look under Insights > Alerts yourself.

## Status

Early release. Every query plans against the tables of the `turbot/digitalocean` 1.3.0 plugin and
is tested against stand-in data. The firewall, SSH key, account and alert checks have also been
run against a live DigitalOcean account. The Droplet, database, Kubernetes and load balancer
checks have not. Check a result before you rely on it, and please report anything that looks
wrong.

## Run it

You need [Steampipe](https://steampipe.io/downloads), [Powerpipe](https://powerpipe.io/downloads),
the DigitalOcean plugin (1.3.0 or later) and a DigitalOcean personal access token with the **Read
Only** scope.

```bash
steampipe plugin install digitalocean
export DIGITALOCEAN_TOKEN=...
steampipe service start

git clone https://github.com/BreakNCo/steampipe-mod-digitalocean-compliance.git
cd steampipe-mod-digitalocean-compliance

powerpipe benchmark run all_controls     # every control, grouped by service
powerpipe benchmark run soc_2          # grouped by SOC 2 reference
powerpipe benchmark run iso_27001      # grouped by ISO/IEC 27001 reference
```

## Develop

`catalog/checks.json`, `catalog/frameworks/*.json` and `queries/*.sql` are the sources.
`controls/`, `all_controls/`, `soc_2/` and `iso_27001/` are generated from them. Do not edit those
by hand.

```bash
node scripts/generate.mjs           # regenerate
node scripts/generate.mjs --check   # fail if the generated files are stale
node --test tests/rules.test.mjs    # rules every change must keep
node tests/run.mjs                  # run every check against stand-in tables
```

The tests need `powerpipe`, `initdb`, `pg_ctl` and `psql`. They start a temporary Postgres and
never contact DigitalOcean.

To add a check:

1. Add its query to `queries/<check_id>.sql`. Return `resource`, `status`, `reason` and
   `connection_name` (plus `region` for regional resources). Never select passwords, tokens or
   connection strings.
2. Add it to `catalog/checks.json` and to at least one framework file.
3. Add rows to `tests/fixtures.sql` and `tests/expected.json`.
4. Regenerate and run the tests.

### Framework views

A framework file only groups existing checks, so a new view needs no new queries. Do not add
material you are not free to publish under this licence. Write checks from DigitalOcean's own
documentation, in your own words.

## Contributing

Issues and pull requests are welcome. Please include test rows for any change to a query.

## Licence

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
