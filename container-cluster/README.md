# container-cluster

Clusters GKE VPC-native, com nós privados, endpoint privado e node pools separados do cluster.

## O que cria

- `google_container_cluster`
- `google_container_node_pool`

## Variável `container_clusters`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `project` | sim |  |
| `location` | sim |  |
| `deletion_protection` | não | `true` |
| `network` | sim |  |
| `subnetwork` | sim |  |
| `networking_mode` | não | `VPC_NATIVE` |
| `ip_allocation_policy.cluster_secondary_range_name` | sim |  |
| `ip_allocation_policy.services_secondary_range_name` | sim |  |
| `private_cluster_config.enable_private_nodes` | não | `true` |
| `private_cluster_config.enable_private_endpoint` | não | `true` |
| `private_cluster_config.master_ipv4_cidr_block` | não | `172.16.0.0/28` |
| `master_authorized_networks_config` | não | não configurado |
| `master_authorized_networks_config.cidr_blocks.cidr_block` | sim |  |
| `master_authorized_networks_config.cidr_blocks.display_name` | não | nenhum |
| `release_channel.channel` | não | `REGULAR` |
| `workload_identity_config` | não | desligado |
| `workload_identity_config.workload_pool` | sim |  |
| `node_pools.name` | sim |  |
| `node_pools.node_count` | não | `1`, ignorado com autoscaling |
| `node_pools.autoscaling` | não | desligado, usa `node_count` |
| `node_pools.autoscaling.min_node_count` | sim |  |
| `node_pools.autoscaling.max_node_count` | sim |  |
| `node_pools.management.auto_repair` | não | `true` |
| `node_pools.management.auto_upgrade` | não | `true` |
| `node_pools.node_config.machine_type` | não | `e2-medium` |
| `node_pools.node_config.disk_size_gb` | não | `50` |
| `node_pools.node_config.disk_type` | não | `pd-balanced` |
| `node_pools.node_config.spot` | não | `false` |
| `node_pools.node_config.service_account` | não | conta padrão do Compute Engine |
| `node_pools.node_config.oauth_scopes` | não | `["https://www.googleapis.com/auth/cloud-platform"]` |
| `node_pools.node_config.labels` | não | `{}` |
| `node_pools.node_config.tags` | não | `[]` |
| `resource_labels` | não | `{}` |

## Exemplo

```hcl
module "container_cluster" {
  source = "git::https://github.com/samela-pessoa/terraform-gcp-modules.git//container-cluster?ref=v1.0.0"

  container_clusters = {
    exemplo = {
      name       = "gke-exemplo-dev"
      project    = "exemplo-dev"
      location   = "southamerica-east1-a"
      network    = var.network_id
      subnetwork = var.subnetwork_id
      ip_allocation_policy = {
        cluster_secondary_range_name  = "pods"
        services_secondary_range_name = "services"
      }
      node_pools = { system = { name = "system" } }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `container_cluster_ids` | ID por cluster |
| `container_node_pool_ids` | Chave `cluster.node_pool` |
| `cluster_endpoints` | Endpoint da API |
| `cluster_ca_certificates` | CA do cluster (`sensitive`) |

## Pontos de atenção

- O cluster é criado sem node pool padrão (`initial_node_count = 0`). Isso exige GKE `1.36.4-gke.1469000` ou mais novo.
- Em cluster regional, `node_count` e os limites de autoscaling valem por zona.
- Sem `node_config.service_account`, os nós usam a conta padrão do Compute Engine. Prefira uma conta dedicada.

## Validação

```bash
cd container-cluster
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, google 8.12.0). Ainda não houve `apply` desta versão.
