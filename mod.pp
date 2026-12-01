mod "digitalocean_compliance" {
  # Hub metadata
  title         = "DigitalOcean Compliance"
  description   = "Run individual configuration and security controls, or SOC 2 and ISO/IEC 27001 benchmarks, across your DigitalOcean account using Powerpipe and Steampipe."
  color         = "#008bcf"
  documentation = file("./docs/index.md")
  categories    = ["compliance", "digitalocean", "public cloud", "security"]

  opengraph {
    title       = "Powerpipe Mod for DigitalOcean Compliance"
    description = "Run individual configuration and security controls, or SOC 2 and ISO/IEC 27001 benchmarks, across your DigitalOcean account using Powerpipe and Steampipe."
  }

  require {
    plugin "digitalocean" {
      min_version = "1.3.0"
    }
  }
}
