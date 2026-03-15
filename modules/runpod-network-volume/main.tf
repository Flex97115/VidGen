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

resource "runpod_network_volume" "this" {
  name           = var.name
  size           = var.size
  data_center_id = var.datacenter
}
