include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/AJCandfield/tf-modules.git//modules/github/repository?ref=d97cf8cae8f50714b2f35e580914e7e195c10237"
}

inputs = {
  name         = "game-project"
  description  = "Source code and assets for a game in development."
  visibility   = "private"
  has_issues   = true
  has_projects = true
}
