select
  urn as resource,
  case when coalesce(features, '[]'::jsonb) ? 'backups' then 'ok' else 'alarm' end as status,
  case
    when coalesce(features, '[]'::jsonb) ? 'backups' then name || ' has backups enabled.'
    else name || ' has backups disabled.'
  end as reason,
  sp_connection_name as connection_name,
  region_slug as region
from
  digitalocean_droplet
