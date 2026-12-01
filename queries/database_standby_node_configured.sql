select
  urn as resource,
  case when num_nodes >= 2 then 'ok' else 'alarm' end as status,
  name || ' runs on ' || coalesce(num_nodes, 0)
    || case when coalesce(num_nodes, 0) = 1 then ' node.' else ' nodes.' end as reason,
  sp_connection_name as connection_name,
  region_slug as region
from
  digitalocean_database
