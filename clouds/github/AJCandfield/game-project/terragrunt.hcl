include "root" {
  path        = find_in_parent_folders("root.hcl")
}

terraform {
  source      = "git::https://github.com/AJCandfield/tf-modules.git//modules/github/repository?ref=8c3ce80c0fa40feb39a3f10c63bcbd952e537dec" # github/repository-v0.2.0
}

inputs = {
  name        = "game-project"
  description = "Source code and assets for a game in development."
  visibility  = "private"
  has_issues  = true
  has_projects= true
}

# The pinned module requires branch protection, which is unavailable on this private repo.
generate "branch_protection_override" {
  path        = "branch_protection_override.tf"
  if_exists   = "overwrite_terragrunt"
  contents    = <<EOF_TF
resource "github_branch_protection" "main" {
  count       = 0
}
EOF_TF
}
