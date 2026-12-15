variable "compute_instances" {
  type = map(object({

    # Campos básicos
    name                      = string
    project                   = string
    zone                      = string
    machine_type              = optional(string, "e2-medium")
    allow_stopping_for_update = optional(bool, true)
    metadata                  = optional(map(string), {})
    tags                      = optional(list(string), []) # tags de rede

    # Disco de boot
    boot_disk = optional(object({
      auto_delete       = optional(bool, true)
      kms_key_self_link = optional(string)
      initialize_params = optional(object({
        image = optional(string, "debian-cloud/debian-13")
        size  = optional(number, 30)
        type  = optional(string, "pd-balanced")
      }), {})
    }), {})

    # Rede (sem IP público)
    network_interface = object({
      subnetwork = string
      network_ip = optional(string)
    })

    # Conta de serviço
    service_account = optional(object({
      email  = string
      scopes = optional(list(string), ["cloud-platform"])
    }))

    # Shielded VM
    shielded_instance_config = optional(object({
      enable_secure_boot          = optional(bool, true)
      enable_vtpm                 = optional(bool, true)
      enable_integrity_monitoring = optional(bool, true)
    }), {})

    # Labels
    labels = optional(map(string), {})
  }))
}
