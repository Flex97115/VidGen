terraform_binary = "tofu"

locals {
  common = read_terragrunt_config(find_in_parent_folders("_env/common.hcl"))
}

# Remote state stored locally per module
remote_state {
  backend = "local"
  config = {
    path = "${get_parent_terragrunt_dir()}/.terraform-state/${path_relative_to_include()}/terraform.tfstate"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

inputs = merge(
  local.common.locals,
)
