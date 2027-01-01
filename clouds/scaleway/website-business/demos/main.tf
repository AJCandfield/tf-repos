variable "registry" {
  description = "Endpoint of the registry that holds the image."
  type        = string
}

variable "image_tag" {
  description = "Commit that the image was built from."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{7,40}$", var.image_tag))
    error_message = "Use the commit printed by \"just image\" in website-business."
  }
}

variable "hostname" {
  description = "Domain of the demos. Empty to use only the address given by Scaleway."
  type        = string
}

resource "scaleway_container_namespace" "demos" {
  name = "website-business-demos"
}

# Easy to type on a phone. To change it: terragrunt apply -replace=random_password.demos
resource "random_password" "demos" {
  length  = 12
  upper   = false
  special = false
}

# Static pages with invented data: the only secret is the password that opens them.
resource "scaleway_container" "demos" {
  name                   = "demos"
  namespace_id           = scaleway_container_namespace.demos.id
  image                  = "${var.registry}/demos:${var.image_tag}"
  port                   = 8080
  privacy                = "public"
  https_connections_only = true

  # The smallest size. One copy, always awake, uses less than the monthly free allowance.
  cpu_limit          = 70
  memory_limit_bytes = 128000000
  min_scale          = 1
  max_scale          = 1

  secret_environment_variables = {
    DEMO_PASSWORD = random_password.demos.result
  }
}

resource "scaleway_container_domain" "demos" {
  count = var.hostname == "" ? 0 : 1

  container_id = scaleway_container.demos.id
  hostname     = var.hostname
}

output "password" {
  description = "Password of the demos. The user name is demo."
  value       = random_password.demos.result
  sensitive   = true
}

output "address" {
  description = "Public address, and what the CNAME of the domain points to."
  value       = scaleway_container.demos.public_endpoint
}
