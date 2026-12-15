mock_provider "google" {}

run "entrada_minima_e_completa" {
  command = plan

  assert {
    condition     = length(output.container_cluster_ids) == 2
    error_message = "Esperadas duas entradas."
  }
}
