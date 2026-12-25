# Terraform and Terragrunt

Always run a separate plan for the target configuration and review it before applying with `-auto-approve`. Stop if the plan fails or contains unexpected changes. Repeat the plan if inputs, configuration or state change before apply. Use the reviewed saved plan when supported.

## Tool environment

Run Terraform and Terragrunt through `mise exec --` in agent shells unless you have verified that mise is active and has loaded the repository environment. For example, run `mise exec -- terragrunt plan` from the target directory. This uses the pinned tools and loads `GITHUB_TOKEN` through the existing `.mise.toml` configuration.
