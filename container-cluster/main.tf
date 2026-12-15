locals {
  # uma entrada por node pool, com a chave "cluster.node_pool"
  node_pools = merge([
    for cluster_key, cluster in var.container_clusters : {
      for pool_key, pool in cluster.node_pools :
      "${cluster_key}.${pool_key}" => merge(pool, { cluster_key = cluster_key })
    }
  ]...)
}

resource "google_container_cluster" "container_cluster" {
  for_each = var.container_clusters

  name                = each.value.name
  project             = each.value.project
  location            = each.value.location
  deletion_protection = each.value.deletion_protection
  network             = each.value.network
  subnetwork          = each.value.subnetwork
  networking_mode     = each.value.networking_mode
  resource_labels     = each.value.resource_labels

  # sem node pool padrão; os nós vêm de google_container_node_pool
  initial_node_count = 0

  ip_allocation_policy {
    cluster_secondary_range_name  = each.value.ip_allocation_policy.cluster_secondary_range_name
    services_secondary_range_name = each.value.ip_allocation_policy.services_secondary_range_name
  }

  private_cluster_config {
    enable_private_nodes    = each.value.private_cluster_config.enable_private_nodes
    enable_private_endpoint = each.value.private_cluster_config.enable_private_endpoint
    master_ipv4_cidr_block  = each.value.private_cluster_config.master_ipv4_cidr_block
  }

  dynamic "master_authorized_networks_config" {
    for_each = each.value.master_authorized_networks_config != null ? [each.value.master_authorized_networks_config] : []

    content {
      dynamic "cidr_blocks" {
        for_each = master_authorized_networks_config.value.cidr_blocks

        content {
          cidr_block   = cidr_blocks.value.cidr_block
          display_name = cidr_blocks.value.display_name
        }
      }
    }
  }

  release_channel {
    channel = each.value.release_channel.channel
  }

  dynamic "workload_identity_config" {
    for_each = each.value.workload_identity_config != null ? [each.value.workload_identity_config] : []

    content {
      workload_pool = workload_identity_config.value.workload_pool
    }
  }
}

resource "google_container_node_pool" "container_node_pool" {
  for_each = local.node_pools

  name     = each.value.name
  project  = var.container_clusters[each.value.cluster_key].project
  location = var.container_clusters[each.value.cluster_key].location
  cluster  = google_container_cluster.container_cluster[each.value.cluster_key].name

  node_count         = each.value.autoscaling == null ? each.value.node_count : null
  initial_node_count = each.value.autoscaling != null ? each.value.autoscaling.min_node_count : null

  dynamic "autoscaling" {
    for_each = each.value.autoscaling != null ? [each.value.autoscaling] : []

    content {
      min_node_count = autoscaling.value.min_node_count
      max_node_count = autoscaling.value.max_node_count
    }
  }

  management {
    auto_repair  = each.value.management.auto_repair
    auto_upgrade = each.value.management.auto_upgrade
  }

  node_config {
    machine_type    = each.value.node_config.machine_type
    disk_size_gb    = each.value.node_config.disk_size_gb
    disk_type       = each.value.node_config.disk_type
    spot            = each.value.node_config.spot
    service_account = each.value.node_config.service_account
    oauth_scopes    = each.value.node_config.oauth_scopes
    labels          = each.value.node_config.labels
    tags            = each.value.node_config.tags
  }
}
