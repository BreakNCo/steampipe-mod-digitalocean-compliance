select
  urn as resource,
  case when coalesce(features, '[]'::jsonb) ? 'monitoring' then 'ok' else 'alarm' end as status,
  case
    when coalesce(features, '[]'::jsonb) ? 'monitoring' then name || ' has monitoring enabled.'
    else name || ' has monitoring disabled.'
  end as reason,
  sp_connection_name as connection_name,
  region_slug as region
from
  digitalocean_droplet
