locals {
  region = "it-mil"

  # Local state is intentionally kept beside each backend-specific leaf.
  state_path = "${get_repo_root()}/clouds/scaleway/${path_relative_to_include()}/terraform.tfstate"
}

remote_state {
  backend = "local"
  generate = {
    path      = "_backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    path = local.state_path
  }
}

# The credentials come from "scw init" or from the SCW_* variables, never from this repository.
generate "provider" {
  path      = "_provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "scaleway" {
  region = "${local.region}"
  zone   = "${local.region}-1"
}
EOF
}

generate "versions" {
  path      = "_versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = "~> 2.97"
    }
  }
}
EOF
}

terraform {
  extra_arguments "lock_timeout" {
    commands  = get_terraform_commands_that_need_locking()
    arguments = ["-lock-timeout=1m"]
  }

  before_hook "validate_scaleway_credentials" {
    commands     = ["plan", "apply"]
    execute      = ["sh", "-c", "test -n \"$SCW_SECRET_KEY\" || test -f \"$HOME/.config/scw/config.yaml\" || { echo 'No Scaleway credentials: run scw init'; exit 1; }"]
    run_on_error = false
  }
}
