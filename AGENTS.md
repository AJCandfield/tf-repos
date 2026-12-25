# Terraform and Terragrunt

Always run a separate plan for the target configuration and review it before applying with `-auto-approve`. Stop if the plan fails or contains unexpected changes. Repeat the plan if inputs, configuration or state change before apply. Use the reviewed saved plan when supported.
