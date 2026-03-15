include "root" {
  path = find_in_parent_folders()
}

locals {
  common = read_terragrunt_config(find_in_parent_folders("_env/common.hcl"))
}

terraform {
  source = "../../../modules/runpod-network-volume"
}

inputs = {
  runpod_api_key = local.common.locals.runpod_api_key
  name           = "vidgen-models"
  size           = 80
  datacenter     = local.common.locals.runpod_datacenter
}
