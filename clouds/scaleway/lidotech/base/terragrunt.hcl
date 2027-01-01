include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "site" {
  config_path = "../site"

  mock_outputs = {
    project_id = "11111111-1111-1111-1111-111111111111"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate"]
}

inputs = {
  project_id = dependency.site.outputs.project_id
}
