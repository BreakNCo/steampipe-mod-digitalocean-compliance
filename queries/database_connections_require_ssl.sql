select
  urn as resource,
  case
    when connection_ssl is false or private_connection_ssl is false then 'alarm'
    when connection_ssl is null then 'info'
    else 'ok'
  end as status,
  case
    when connection_ssl is false or private_connection_ssl is false
      then name || ' offers a connection without SSL.'
    when connection_ssl is null then name || ' did not report whether SSL is used.'
    else name || ' uses SSL for its connections.'
  end as reason,
  sp_connection_name as connection_name,
  region_slug as region
from
  digitalocean_database
