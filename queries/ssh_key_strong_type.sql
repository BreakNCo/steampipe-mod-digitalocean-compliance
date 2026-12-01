with parsed as (
  select
    id,
    -- Not the key's name: it is often a person's name or email address.
    'SSH key ' || id as label,
    sp_connection_name,
    split_part(btrim(public_key), ' ', 1) as key_type,
    split_part(btrim(public_key), ' ', 2) as body
  from
    digitalocean_key
),
sized as (
  select
    *,
    case
      when key_type = 'ssh-rsa' and body ~ '^[A-Za-z0-9+/]+={0,2}$' and length(body) % 4 = 0
        then octet_length(decode(body, 'base64'))
    end as rsa_bytes
  from
    parsed
)
select
  'do:key:' || id as resource,
  case
    when key_type = 'ssh-dss' then 'alarm'
    when key_type = 'ssh-rsa' and rsa_bytes is null then 'info'
    when key_type = 'ssh-rsa' and rsa_bytes < 270 then 'alarm'
    else 'ok'
  end as status,
  case
    when key_type = 'ssh-dss' then label || ' is a DSA key.'
    when key_type = 'ssh-rsa' and rsa_bytes is null then label || ' could not be measured.'
    when key_type = 'ssh-rsa' and rsa_bytes < 270 then label || ' is an RSA key shorter than 2048 bits.'
    else label || ' uses an accepted key type (' || key_type || ').'
  end as reason,
  sp_connection_name as connection_name
from
  sized
