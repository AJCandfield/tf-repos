include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/AJCandfield/tf-modules.git//modules/github/repository?ref=42e0ec2848629991c47f481348c59cb65f97b8fd" # github/repository-v0.3.0 (expected, pre-release)
}

inputs = {
  name         = "game-project"
  description  = "Source code and assets for a game in development."
  visibility   = "private"
  has_issues   = true
  has_projects = true
}
