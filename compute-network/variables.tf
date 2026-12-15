variable "compute_networks" {
  type = map(object({

    # Campos básicos
    name                    = string
    project                 = string
    auto_create_subnetworks = optional(bool, false)
    routing_mode            = optional(string, "REGIONAL")

    # Subnets
    subnetworks = map(object({
      name                     = string
      region                   = string
      ip_cidr_range            = string
      private_ip_google_access = optional(bool, true)
      secondary_ip_range = optional(map(object({
        range_name    = string
        ip_cidr_range = string
      })), {})
    }))

    # Firewall
    firewalls = optional(map(object({
      name               = string
      direction          = optional(string, "INGRESS")
      source_ranges      = optional(list(string)) # INGRESS
      destination_ranges = optional(list(string)) # EGRESS
      target_tags        = optional(list(string))
      allow = list(object({
        protocol = string
        ports    = optional(list(string))
      }))
    })), {})

    # Saída para a internet sem IP público
    router = optional(object({
      name   = string
      region = string
    }))
    router_nat = optional(object({
      name = string
    }))
  }))

  validation {
    condition     = alltrue([for v in var.compute_networks : v.router_nat == null || v.router != null])
    error_message = "O router_nat precisa de um router na mesma rede."
  }

  validation {
    condition     = alltrue(flatten([for v in var.compute_networks : [for f in values(v.firewalls) : f.direction != "INGRESS" || f.source_ranges != null]]))
    error_message = "Regra de firewall INGRESS precisa de source_ranges."
  }
}
