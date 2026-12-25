include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/AJCandfield/tf-modules.git//modules/github/repository?ref=adf431d3d50088d342300acebcf6d5bbff2a141e"
}

inputs = {
  name         = "game-project"
  description  = "Source code and assets for a game in development."
  visibility   = "private"
  has_issues   = true
  has_projects = true

  secret_scanning                 = false
  secret_scanning_push_protection = false
}
