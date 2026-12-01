with rules as (
  select
    d.id,
    count(r.rule) as total,
    count(r.rule) filter (
      where r.rule ->> 'type' = 'ip_addr'
        and (r.rule ->> 'value' in ('0.0.0.0', '::') or r.rule ->> 'value' like '%/0')
    ) as open_to_all
  from
    digitalocean_database as d
    left join lateral jsonb_array_elements(coalesce(d.firewall_rules, '[]'::jsonb)) as r(rule) on true
  group by
    d.id
)
select
  d.urn as resource,
  case when r.total = 0 or r.open_to_all > 0 then 'alarm' else 'ok' end as status,
  case
    when r.total = 0 then d.name || ' has no trusted sources configured.'
    when r.open_to_all > 0 then d.name || ' trusts every address.'
    else d.name || ' only accepts connections from its trusted sources.'
  end as reason,
  d.sp_connection_name as connection_name,
  d.region_slug as region
from
  digitalocean_database as d
  join rules as r on r.id = d.id
