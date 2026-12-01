with plain as (
  select distinct
    l.id
  from
    digitalocean_load_balancer as l,
    jsonb_array_elements(coalesce(l.forwarding_rules, '[]'::jsonb)) as r(rule)
  where
    r.rule ->> 'entry_protocol' = 'http'
)
select
  l.urn as resource,
  case
    when p.id is not null and l.redirect_http_to_https is not true then 'alarm'
    else 'ok'
  end as status,
  case
    when p.id is null then l.name || ' does not accept plain HTTP.'
    when l.redirect_http_to_https then l.name || ' redirects HTTP to HTTPS.'
    else l.name || ' accepts HTTP and does not redirect it to HTTPS.'
  end as reason,
  l.sp_connection_name as connection_name,
  l.region_slug as region
from
  digitalocean_load_balancer as l
  left join plain as p on p.id = l.id
