// Benchmarks and controls for specific services override the "service" tag.
locals {
  digitalocean_compliance_common_tags = {
    category = "Compliance"
    plugin   = "digitalocean"
    service  = "DigitalOcean"
  }
}
