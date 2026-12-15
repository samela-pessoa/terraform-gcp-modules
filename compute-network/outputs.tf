# IDs
output "compute_network_ids" {
  description = "IDs das redes, por chave."
  value       = { for k, v in google_compute_network.compute_network : k => v.id }
}

output "compute_subnetwork_ids" {
  description = "IDs das subnets, com a chave \"rede.subnet\"."
  value       = { for k, v in google_compute_subnetwork.compute_subnetwork : k => v.id }

  # quem consome a subnet só começa depois que o NAT existe
  depends_on = [google_compute_router_nat.compute_router_nat]
}
