select
  urn as resource,
  case when auto_upgrade then 'ok' else 'alarm' end as status,
  case
    when auto_upgrade then name || ' upgrades to new patch releases automatically.'
    else name || ' has automatic upgrades turned off.'
  end as reason,
  sp_connection_name as connection_name,
  region_slug as region
from
  digitalocean_kubernetes_cluster
