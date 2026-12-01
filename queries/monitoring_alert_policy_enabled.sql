with enabled_policies as (
  select
    sp_connection_name,
    count(*) filter (where enabled) as total
  from
    digitalocean_alert_policy
  group by
    sp_connection_name
)
select
  'do:account:' || a.uuid as resource,
  -- Finding none is not a failure: the plugin cannot see rules made in DigitalOcean Insights.
  case when coalesce(p.total, 0) > 0 then 'ok' else 'info' end as status,
  case
    when coalesce(p.total, 0) > 0
      then 'The account has ' || p.total || ' enabled alert ' || case when p.total = 1 then 'policy.' else 'policies.' end
    else 'No enabled alert policy was found. The scan cannot read rules created in DigitalOcean Insights, so check Insights > Alerts.'
  end as reason,
  a.sp_connection_name as connection_name
from
  digitalocean_account as a
  left join enabled_policies as p on p.sp_connection_name = a.sp_connection_name
