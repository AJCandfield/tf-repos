include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  monthly_limit = 5
}
