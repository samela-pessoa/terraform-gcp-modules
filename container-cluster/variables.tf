variable "container_clusters" {
  type = map(object({

    # Campos básicos
    name                = string
    project             = string
    location            = string
    deletion_protection = optional(bool, true)

    # Rede (VPC-native)
    network         = string
    subnetwork      = string
    networking_mode = optional(string, "VPC_NATIVE")
    ip_allocation_policy = object({
      cluster_secondary_range_name  = string
      services_secondary_range_name = string
    })

    # Cluster privado
    private_cluster_config = optional(object({
      enable_private_nodes    = optional(bool, true)
      enable_private_endpoint = optional(bool, true)
      master_ipv4_cidr_block  = optional(string, "172.16.0.0/28")
    }), {})
    master_authorized_networks_config = optional(object({
      cidr_blocks = list(object({
        cidr_block   = string
        display_name = optional(string)
      }))
    }))

    # Versões e identidade
    release_channel = optional(object({
      channel = optional(string, "REGULAR")
    }), {})
    workload_identity_config = optional(object({
      workload_pool = string
    }))

    # Node pools
    node_pools = map(object({
      name       = string
      node_count = optional(number, 1) # ignorado quando há autoscaling
      autoscaling = optional(object({
        min_node_count = number
        max_node_count = number
      }))
      management = optional(object({
        auto_repair  = optional(bool, true)
        auto_upgrade = optional(bool, true)
      }), {})
      node_config = optional(object({
        machine_type    = optional(string, "e2-medium")
        disk_size_gb    = optional(number, 50)
        disk_type       = optional(string, "pd-balanced")
        spot            = optional(bool, false)
        service_account = optional(string)
        oauth_scopes    = optional(list(string), ["https://www.googleapis.com/auth/cloud-platform"])
        labels          = optional(map(string), {})
        tags            = optional(list(string), [])
      }), {})
    }))

    # Labels
    resource_labels = optional(map(string), {})
  }))
}
