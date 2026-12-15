# IDs
output "compute_instance_ids" {
  description = "IDs das VMs, por chave."
  value       = { for k, v in google_compute_instance.compute_instance : k => v.id }
}

# Rede
output "private_ips" {
  description = "IP privado de cada VM."
  value       = { for k, v in google_compute_instance.compute_instance : k => v.network_interface[0].network_ip }
}
