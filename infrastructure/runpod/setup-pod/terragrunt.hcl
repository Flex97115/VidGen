include "root" {
  path = find_in_parent_folders()
}

locals {
  common = read_terragrunt_config(find_in_parent_folders("_env/common.hcl"))
}

dependency "network_volume" {
  config_path = "../network-volume"

  mock_outputs = {
    network_volume_id = "mock-volume-id"
  }
}

terraform {
  source = "../../../modules/runpod-pod"
}

inputs = {
  runpod_api_key      = local.common.locals.runpod_api_key
  name                = "vidgen-setup"
  gpu_type            = "NVIDIA RTX 2000 Ada Generation"
  image               = "runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04"
  network_volume_id   = dependency.network_volume.outputs.network_volume_id
  datacenter          = local.common.locals.runpod_datacenter
  ssh_public_key      = get_env("SSH_PUBLIC_KEY", "")
  container_disk_size = 5
}
