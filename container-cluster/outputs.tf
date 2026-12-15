# IDs
output "container_cluster_ids" {
  description = "IDs dos clusters, por chave."
  value       = { for k, v in google_container_cluster.container_cluster : k => v.id }
}

output "container_node_pool_ids" {
  description = "IDs dos node pools, com a chave \"cluster.node_pool\"."
  value       = { for k, v in google_container_node_pool.container_node_pool : k => v.id }
}

# Endpoints
output "cluster_endpoints" {
  description = "Endpoint da API de cada cluster."
  value       = { for k, v in google_container_cluster.container_cluster : k => v.endpoint }
}

# Certificados
output "cluster_ca_certificates" {
  description = "Certificado da CA (base64), usado no kubeconfig."
  value       = { for k, v in google_container_cluster.container_cluster : k => try(v.master_auth[0].cluster_ca_certificate, null) }
  sensitive   = true
}
