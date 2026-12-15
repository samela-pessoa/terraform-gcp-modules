resource "google_compute_instance" "compute_instance" {
  for_each = var.compute_instances

  name                      = each.value.name
  project                   = each.value.project
  zone                      = each.value.zone
  machine_type              = each.value.machine_type
  allow_stopping_for_update = each.value.allow_stopping_for_update
  tags                      = each.value.tags
  labels                    = each.value.labels

  # acesso por OS Login, sem chaves SSH do projeto
  metadata = merge(
    { "enable-oslogin" = "TRUE", "block-project-ssh-keys" = "TRUE" },
    each.value.metadata
  )

  boot_disk {
    auto_delete       = each.value.boot_disk.auto_delete
    kms_key_self_link = each.value.boot_disk.kms_key_self_link

    initialize_params {
      image = each.value.boot_disk.initialize_params.image
      size  = each.value.boot_disk.initialize_params.size
      type  = each.value.boot_disk.initialize_params.type
    }
  }

  network_interface {
    subnetwork = each.value.network_interface.subnetwork
    network_ip = each.value.network_interface.network_ip
  }

  dynamic "service_account" {
    for_each = each.value.service_account != null ? [each.value.service_account] : []

    content {
      email  = service_account.value.email
      scopes = service_account.value.scopes
    }
  }

  shielded_instance_config {
    enable_secure_boot          = each.value.shielded_instance_config.enable_secure_boot
    enable_vtpm                 = each.value.shielded_instance_config.enable_vtpm
    enable_integrity_monitoring = each.value.shielded_instance_config.enable_integrity_monitoring
  }
}
