# compute-network

VPCs no GCP com subnets, ranges secundários, regras de firewall e Cloud NAT.

## O que cria

- `google_compute_network`
- `google_compute_subnetwork`
- `google_compute_firewall`
- `google_compute_router`
- `google_compute_router_nat`

## Variável `compute_networks`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `project` | sim |  |
| `auto_create_subnetworks` | não | `false` |
| `routing_mode` | não | `REGIONAL` |
| `subnetworks.name` | sim |  |
| `subnetworks.region` | sim |  |
| `subnetworks.ip_cidr_range` | sim |  |
| `subnetworks.private_ip_google_access` | não | `true` |
| `subnetworks.secondary_ip_range` | não | nenhuma |
| `subnetworks.secondary_ip_range.range_name` | sim |  |
| `subnetworks.secondary_ip_range.ip_cidr_range` | sim |  |
| `firewalls` | não | nenhuma regra |
| `firewalls.name` | sim |  |
| `firewalls.direction` | não | `INGRESS` |
| `firewalls.source_ranges` | não | nenhuma, exigida em `INGRESS` |
| `firewalls.destination_ranges` | não | nenhuma, usada em `EGRESS` |
| `firewalls.target_tags` | não | todas as VMs da rede |
| `firewalls.allow.protocol` | sim |  |
| `firewalls.allow.ports` | não | todas as portas do protocolo |
| `router` | não | sem router |
| `router.name` | sim |  |
| `router.region` | sim |  |
| `router_nat` | não | sem NAT |
| `router_nat.name` | sim |  |

## Exemplo

```hcl
module "compute_network" {
  source = "git::https://github.com/samela-pessoa/terraform-gcp-modules.git//compute-network?ref=v1.0.0"

  compute_networks = {
    exemplo = {
      name    = "vpc-exemplo-dev"
      project = "exemplo-dev"
      subnetworks = {
        gke = { name = "snet-gke-exemplo-dev", region = "southamerica-east1", ip_cidr_range = "10.30.0.0/22" }
      }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `compute_network_ids` | ID por rede |
| `compute_subnetwork_ids` | ID por subnet, chave `rede.subnet` |

## Pontos de atenção

- `router_nat` exige `router`. O Cloud NAT atende só as subnets da região do router.
- Regras de entrada (`INGRESS`) precisam de `source_ranges`, e o módulo recusa a regra sem esse campo. Regras de saída usam `destination_ranges`.

## Validação

```bash
cd compute-network
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, google 8.12.0). Ainda não houve `apply` desta versão.
