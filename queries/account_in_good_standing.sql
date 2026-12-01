select
  'do:account:' || uuid as resource,
  case when status = 'active' and email_verified then 'ok' else 'alarm' end as status,
  case
    when status is distinct from 'active' then 'The account status is ' || coalesce(status, 'unknown') || '.'
    when email_verified is not true then 'The account email address is not verified.'
    else 'The account is active and its email address is verified.'
  end as reason,
  sp_connection_name as connection_name
from
  digitalocean_account
