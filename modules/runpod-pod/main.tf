terraform {
  required_providers {
    runpod = {
      source  = "decentralized-infrastructure/runpod"
      version = "1.0.1"
    }
  }
}

provider "runpod" {
  api_key = var.runpod_api_key
}

resource "runpod_pod" "this" {
  name          = var.name
  image_name    = var.image
  gpu_count     = 1
  interruptible = false

  gpu_type_ids    = [var.gpu_type]
  data_center_ids = [var.datacenter]

  container_disk_in_gb = var.container_disk_size

  volume_mount_path = "/runpod-volume"
  network_volume_id = var.network_volume_id

  ports = var.ports

  env = merge({ "PUBLIC_KEY" = var.ssh_public_key }, var.env)
}
