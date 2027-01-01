include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  # What "just site" wrote in website-business.
  files = "${get_repo_root()}/../website-business/dist-site"
}
