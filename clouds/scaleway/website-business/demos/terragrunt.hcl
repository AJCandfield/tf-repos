include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "registry" {
  config_path = "../registry"

  mock_outputs = {
    endpoint = "rg.it-mil.scw.eu/ajc-website-business"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate"]
}

inputs = {
  registry = dependency.registry.outputs.endpoint

  # The commit of website-business that the image was built from.
  image_tag = "de044112cea5"

  # Such as "demo.example.com", once its CNAME points to the address in the outputs.
  hostname = ""
}
