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

dependency "base" {
  config_path = "../base"

  mock_outputs = {
    registry     = "rg.it-mil.scw.eu/ajc-lidotech"
    database_url = "postgres://user:password@example.com:5432/admin-console"
    mail = {
      host     = "smtp.example.com"
      port     = 587
      user     = "user"
      password = "password"
      from     = "avvisi@example.com"
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate"]
}

inputs = {
  project_id   = dependency.site.outputs.project_id
  registry     = dependency.base.outputs.registry
  database_url = dependency.base.outputs.database_url
  mail         = dependency.base.outputs.mail

  # The commit of website-business that "just admin-console-online image" was run on.
  image_tag = "ded64aab3fa2"
}
