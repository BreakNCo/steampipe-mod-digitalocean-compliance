-- Stand-in tables shaped like turbot/digitalocean v1.3.0 (only the columns the queries read).
-- Every value is invented. The keys are throwaway public keys.

create table digitalocean_firewall (
  id text, urn text, name text, status text,
  droplet_ids jsonb, inbound_rules jsonb, tags jsonb, sp_connection_name text
);
insert into digitalocean_firewall values
  ('f1', 'do:firewall:f1', 'fw-open-ssh', 'succeeded', '[]',
   '[{"protocol":"tcp","ports":"22","sources":{"addresses":["0.0.0.0/0","::/0"]}}]', '{}', 'digitalocean'),
  ('f2', 'do:firewall:f2', 'fw-wide-range', 'succeeded', '[]',
   '[{"protocol":"tcp","ports":"1-10000","sources":{"addresses":["::/0"]}}]', '{}', 'digitalocean'),
  ('f3', 'do:firewall:f3', 'fw-all-ports', 'succeeded', '[]',
   '[{"protocol":"tcp","ports":"0","sources":{"addresses":["0.0.0.0/0"]}}]', '{}', 'digitalocean'),
  ('f4', 'do:firewall:f4', 'fw-safe', 'succeeded', '[101]',
   '[{"protocol":"tcp","ports":"22","sources":{"addresses":["10.0.0.0/8"]}},
     {"protocol":"tcp","ports":"443","sources":{"addresses":["0.0.0.0/0"]}},
     {"protocol":"icmp","sources":{"addresses":["0.0.0.0/0"]}},
     {"protocol":"tcp","ports":"5432","sources":{"tags":["web"]}}]', '{"web": true}', 'digitalocean'),
  ('f5', 'do:firewall:f5', 'fw-failed', 'failed', '[103]', null, '{}', 'digitalocean');

create table digitalocean_droplet (
  id bigint, urn text, name text, features jsonb, tags jsonb,
  public_ipv4 inet, public_ipv6 inet, region_slug text, sp_connection_name text
);
insert into digitalocean_droplet values
  (101, 'do:droplet:101', 'web-1', '["backups","monitoring"]', '{}', '203.0.113.1', null, 'blr1', 'digitalocean'),
  (102, 'do:droplet:102', 'api-1', '[]', '{"web": true}', '203.0.113.2', null, 'blr1', 'digitalocean'),
  (103, 'do:droplet:103', 'worker-3', null, '{}', '203.0.113.3', null, 'nyc3', 'digitalocean'),
  (104, 'do:droplet:104', 'internal-1', '["monitoring"]', null, null, null, 'nyc3', 'digitalocean');

create table digitalocean_database (
  id text, urn text, name text, firewall_rules jsonb, connection_ssl boolean,
  private_connection_ssl boolean, num_nodes bigint, region_slug text, sp_connection_name text
);
insert into digitalocean_database values
  ('d1', 'do:database:d1', 'prod-pg', '[]', true, null, 1, 'blr1', 'digitalocean'),
  ('d2', 'do:database:d2', 'open-mysql', '[{"type":"ip_addr","value":"0.0.0.0/0"}]', false, true, 2, 'blr1', 'digitalocean'),
  ('d3', 'do:database:d3', 'orders-pg', '[{"type":"droplet","value":"101"},{"type":"ip_addr","value":"203.0.113.4"}]', true, false, 3, 'nyc3', 'digitalocean'),
  ('d4', 'do:database:d4', 'cache-redis', '[{"type":"ip_addr","value":"10.0.0.0/8"}]', null, null, 2, 'nyc3', 'digitalocean');

create table digitalocean_kubernetes_cluster (
  urn text, name text, auto_upgrade boolean, region_slug text, sp_connection_name text
);
insert into digitalocean_kubernetes_cluster values
  ('do:kubernetesCluster:k1', 'prod-k8s', true, 'blr1', 'digitalocean'),
  ('do:kubernetesCluster:k2', 'old-k8s', false, 'nyc3', 'digitalocean');

create table digitalocean_load_balancer (
  id text, urn text, name text, forwarding_rules jsonb, redirect_http_to_https boolean,
  region_slug text, sp_connection_name text
);
insert into digitalocean_load_balancer values
  ('l1', 'do:loadBalancer:l1', 'plain-lb', '[{"entry_protocol":"http","entry_port":80}]', false, 'blr1', 'digitalocean'),
  ('l2', 'do:loadBalancer:l2', 'redirect-lb', '[{"entry_protocol":"http","entry_port":80},{"entry_protocol":"https","entry_port":443}]', true, 'blr1', 'digitalocean'),
  ('l3', 'do:loadBalancer:l3', 'tls-lb', '[{"entry_protocol":"https","entry_port":443}]', false, 'nyc3', 'digitalocean'),
  ('l4', 'do:loadBalancer:l4', 'unset-lb', '[{"entry_protocol":"http","entry_port":8080}]', null, 'nyc3', 'digitalocean');

create table digitalocean_account (
  uuid text, status text, email_verified boolean, sp_connection_name text
);
insert into digitalocean_account values
  ('a1', 'active', true, 'digitalocean'),
  ('a2', 'warning', true, 'digitalocean_two');

create table digitalocean_alert_policy (enabled boolean, sp_connection_name text);
insert into digitalocean_alert_policy values
  (true, 'digitalocean'),
  (true, 'digitalocean'),
  (false, 'digitalocean_two');

create table digitalocean_key (id bigint, name text, public_key text, sp_connection_name text);
insert into digitalocean_key values
  (1, 'old-rsa', 'ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAAAgQDXVzAaL/f/y0AHUFE1xIKMTz0Iw92reJfW+FJ/JdhHXd5DE+SSyuJWcF4hnDBehjZUyRCkcV9Q53dAh7FIDNlu/saC2ms553ABO0pjhauYdmNyE/EeMOydIwPdzmkPix37QXmw3tT1WpbupuiFzPkTOKcHjq2NJdfkj+vvxSwrbw== fixture-rsa1024', 'digitalocean'),
  (2, 'new-rsa', 'ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDHldFKhhWrN/rK65HCdceuEroaQCtuvgzWViaqSnkQByxl1ehKkMRMv1iZWkNbRAlJWlPkiiW1MIDhhnodQZfy5fSdsQyK22EnTQw21e/aEy9og9b70dMkWAVrBYGBnQH+v+zceXFNILpDkZCenWlOwpR/NcpxtxMddJB8/qdbiB+LjZPG10Tc7YjXFoHdEmZjvY77G7ks3GDctlhxP4Oa142IwapeuGDhxDkU3lrwwccIcZW8FWsCB96OWAH7HwxtdXhMi5C0LDFQVQxiB74OywAbzHLJc0l0TkfhD/VLFeauZX6LhpbcjA5M96D1FuAeUN9h7Ln2UKC4thklp2Bn fixture-rsa2048', 'digitalocean'),
  (3, 'ed', 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG43e7XG5KGZN5Kmtbj1ao1a0p1jCuQ8IAy/d59eZE5n fixture-ed', 'digitalocean'),
  (4, 'dsa', 'ssh-dss AAAAB3NzaC1kc3MAAAAA fixture-dsa', 'digitalocean'),
  (5, 'garbled', 'ssh-rsa not!base64 fixture-bad', 'digitalocean');
