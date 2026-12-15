locals {
  # uma entrada por subnet e por regra, com a chave "rede.item"
  subnetworks = merge([
    for network_key, network in var.compute_networks : {
      for subnet_key, subnet in network.subnetworks :
      "${network_key}.${subnet_key}" => merge(subnet, { network_key = network_key })
    }
  ]...)

  firewalls = merge([
    for network_key, network in var.compute_networks : {
      for rule_key, rule in network.firewalls :
      "${network_key}.${rule_key}" => merge(rule, { network_key = network_key })
    }
  ]...)

  routers     = { for k, v in var.compute_networks : k => v if v.router != null }
  router_nats = { for k, v in var.compute_networks : k => v if v.router_nat != null }
}

resource "google_compute_network" "compute_network" {
  for_each = var.compute_networks

  name                    = each.value.name
  project                 = each.value.project
  auto_create_subnetworks = each.value.auto_create_subnetworks
  routing_mode            = each.value.routing_mode
}

resource "google_compute_subnetwork" "compute_subnetwork" {
  for_each = local.subnetworks

  name                     = each.value.name
  project                  = var.compute_networks[each.value.network_key].project
  network                  = google_compute_network.compute_network[each.value.network_key].id
  region                   = each.value.region
  ip_cidr_range            = each.value.ip_cidr_range
  private_ip_google_access = each.value.private_ip_google_access

  dynamic "secondary_ip_range" {
    for_each = each.value.secondary_ip_range

    content {
      range_name    = secondary_ip_range.value.range_name
      ip_cidr_range = secondary_ip_range.value.ip_cidr_range
    }
  }
}

resource "google_compute_firewall" "compute_firewall" {
  for_each = local.firewalls

  name               = each.value.name
  project            = var.compute_networks[each.value.network_key].project
  network            = google_compute_network.compute_network[each.value.network_key].id
  direction          = each.value.direction
  source_ranges      = each.value.source_ranges
  destination_ranges = each.value.destination_ranges
  target_tags        = each.value.target_tags

  dynamic "allow" {
    for_each = each.value.allow

    content {
      protocol = allow.value.protocol
      ports    = allow.value.ports
    }
  }
}

resource "google_compute_router" "compute_router" {
  for_each = local.routers

  name    = each.value.router.name
  project = each.value.project
  region  = each.value.router.region
  network = google_compute_network.compute_network[each.key].id
}

resource "google_compute_router_nat" "compute_router_nat" {
  for_each = local.router_nats

  name                               = each.value.router_nat.name
  project                            = each.value.project
  region                             = each.value.router.region
  router                             = google_compute_router.compute_router[each.key].name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
