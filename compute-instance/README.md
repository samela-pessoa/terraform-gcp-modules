# compute-instance

VMs no Compute Engine sem IP público, com OS Login e Shielded VM.

## O que cria

- `google_compute_instance`

## Variável `compute_instances`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `project` | sim |  |
| `zone` | sim |  |
| `machine_type` | não | `e2-medium` |
| `allow_stopping_for_update` | não | `true`, para trocar `machine_type` parando a VM |
| `metadata` | não | `{}`. O módulo acrescenta `enable-oslogin` e `block-project-ssh-keys` como `TRUE` |
| `tags` | não | `[]` (tags de rede) |
| `boot_disk.auto_delete` | não | `true` |
| `boot_disk.kms_key_self_link` | não | chave gerenciada pelo Google |
| `boot_disk.initialize_params.image` | não | `debian-cloud/debian-13` |
| `boot_disk.initialize_params.size` | não | `30` |
| `boot_disk.initialize_params.type` | não | `pd-balanced` |
| `network_interface.subnetwork` | sim |  |
| `network_interface.network_ip` | não | IP interno automático |
| `service_account` | não | sem conta de serviço |
| `service_account.email` | sim |  |
| `service_account.scopes` | não | `["cloud-platform"]` |
| `shielded_instance_config.enable_secure_boot` | não | `true` |
| `shielded_instance_config.enable_vtpm` | não | `true` |
| `shielded_instance_config.enable_integrity_monitoring` | não | `true` |
| `labels` | não | `{}` |

## Exemplo

```hcl
module "compute_instance" {
  source = "git::https://github.com/samela-pessoa/terraform-gcp-modules.git//compute-instance?ref=v1.0.0"

  compute_instances = {
    exemplo = {
      name              = "vm-exemplo-dev"
      project           = "exemplo-dev"
      zone              = "southamerica-east1-a"
      network_interface = { subnetwork = var.subnetwork_id }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `compute_instance_ids` | ID por VM |
| `private_ips` | IP privado |

## Pontos de atenção

- Para acesso via IAP, libere `35.235.240.0/20` na porta 22 e use a tag de rede correspondente.

## Validação

```bash
cd compute-instance
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, google 8.12.0). Ainda não houve `apply` desta versão.
