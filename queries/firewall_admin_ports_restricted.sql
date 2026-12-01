with open_rules as (
  select
    f.id,
    coalesce(r.rule ->> 'ports', '') as ports
  from
    digitalocean_firewall as f,
    jsonb_array_elements(coalesce(f.inbound_rules, '[]'::jsonb)) as r(rule)
  where
    r.rule ->> 'protocol' in ('tcp', 'udp')
    and r.rule -> 'sources' -> 'addresses' ?| array['0.0.0.0/0', '::/0']
),
exposed as (
  select
    o.id,
    string_agg(distinct p.label, ', ' order by p.label) as services
  from
    open_rules as o
    join (values (22, 'SSH (22)'), (3389, 'RDP (3389)')) as p(port, label) on
      case
        when o.ports in ('', '0', 'all') then true
        when o.ports ~ '^[0-9]+$' then o.ports::int = p.port
        when o.ports ~ '^[0-9]+-[0-9]+$'
          then p.port between split_part(o.ports, '-', 1)::int and split_part(o.ports, '-', 2)::int
        else false
      end
  group by
    o.id
)
select
  f.urn as resource,
  case when e.id is null then 'ok' else 'alarm' end as status,
  case
    when e.id is null then f.name || ' does not open SSH or RDP to the internet.'
    -- The plugin does not return a rule's action, so a Deny rule matches too.
    else f.name || ' has a rule for ' || e.services || ' from any address. A Deny rule exposes nothing, but the scan cannot tell it from an Allow rule.'
  end as reason,
  f.sp_connection_name as connection_name
from
  digitalocean_firewall as f
  left join exposed as e on e.id = f.id
