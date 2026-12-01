# DigitalOcean Compliance Mod

Run individual configuration and security controls, or `SOC 2` and `ISO/IEC 27001` benchmarks,
across your DigitalOcean account.

## Getting started

Install [Powerpipe](https://powerpipe.io/downloads) and [Steampipe](https://steampipe.io/downloads),
then the [DigitalOcean plugin](https://hub.steampipe.io/plugins/turbot/digitalocean):

```sh
steampipe plugin install digitalocean
export DIGITALOCEAN_TOKEN=...   # a personal access token with the Read Only scope
steampipe service start
```

Get the mod and run a benchmark:

```sh
git clone https://github.com/BreakNCo/steampipe-mod-digitalocean-compliance.git
cd steampipe-mod-digitalocean-compliance
powerpipe benchmark run all_controls
powerpipe benchmark run soc_2
powerpipe benchmark run iso_27001
```

The framework references show where a control can serve as supporting evidence. The mapping and
wording are the maintainers' own. Passing the controls does not make anyone compliant or certified.

## Open source and contributing

Apache License 2.0. Issues and pull requests are welcome; see the README for how to add a control.

This project is independent. It is not affiliated with or endorsed by DigitalOcean, Turbot, the
AICPA, ISO or IEC.
