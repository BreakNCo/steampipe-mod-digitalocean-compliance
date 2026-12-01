with protected as (
  select distinct
    d.id
  from
    digitalocean_droplet as d
    join digitalocean_firewall as f on
      f.sp_connection_name = d.sp_connection_name
      and coalesce(f.status, '') <> 'failed'
      and (
        coalesce(f.droplet_ids, '[]'::jsonb) @> to_jsonb(d.id)
        or exists (
          select 1
          from jsonb_object_keys(coalesce(f.tags, '{}'::jsonb)) as t(tag)
          where coalesce(d.tags, '{}'::jsonb) ? t.tag
        )
      )
)
select
  d.urn as resource,
  case
    when p.id is not null then 'ok'
    when d.public_ipv4 is null and d.public_ipv6 is null then 'skip'
    else 'alarm'
  end as status,
  case
    when p.id is not null then d.name || ' is covered by a cloud firewall.'
    when d.public_ipv4 is null and d.public_ipv6 is null then d.name || ' has no public address.'
    else d.name || ' has a public address and no cloud firewall.'
  end as reason,
  d.sp_connection_name as connection_name,
  d.region_slug as region
from
  digitalocean_droplet as d
  left join protected as p on p.id = d.id
