variable "project_id" {
  type = string
}

variable "registry" {
  type = string
}

variable "database_url" {
  description = "With the server's own login."
  type        = string
  sensitive   = true
}

variable "google" {
  description = "The OAuth client that the staff sign in with, as Google's file gives it."
  type = object({
    client_id     = string
    client_secret = string
  })
  sensitive = true

  validation {
    condition     = var.google.client_id != "" && var.google.client_secret != ""
    error_message = "Google's file is missing: ~/.admin-console/google.json."
  }
}

variable "image_tag" {
  type = string
}

locals {
  domain = "lidotech.it"
  host   = "console.${local.domain}"
  # Beside its database, which exists only there: a page asks it several questions.
  region = "fr-par"
}

resource "scaleway_container_namespace" "admin_console" {
  name       = "lidotech-admin-console"
  project_id = var.project_id
  region     = local.region
}

# Anyone can reach the sign-in page. Everything after it is for the accounts in its own database.
resource "scaleway_container" "admin_console" {
  name                   = "admin-console"
  region                 = local.region
  namespace_id           = scaleway_container_namespace.admin_console.id
  image                  = "${var.registry}/admin-console:${var.image_tag}"
  port                   = 8080
  privacy                = "public"
  https_connections_only = true

  # One copy at most, so that two cannot do the daily work together. It sleeps when unused.
  cpu_limit          = 250
  memory_limit_bytes = 256000000
  min_scale          = 0
  max_scale          = 1

  environment_variables = {
    TRADE            = "studio"
    PUBLIC_ORIGIN    = "https://${local.host}"
    CLIENT_IP_HEADER = "X-Real-IP"
    RUN_DAILY        = "true"
    # Only its form is let in.
    FORM_ORIGIN = "https://www.${local.domain}"
  }

  secret_environment_variables = {
    DATABASE_URL         = var.database_url
    GOOGLE_CLIENT_ID     = var.google.client_id
    GOOGLE_CLIENT_SECRET = var.google.client_secret
  }
}

# Any request wakes the server, which then does the work of the day by itself.
resource "scaleway_container_cron" "daily" {
  region       = local.region
  container_id = scaleway_container.admin_console.id
  schedule     = "15 6 * * *"
  args         = jsonencode({})
}

resource "scaleway_domain_record" "console" {
  dns_zone = local.domain
  name     = "console"
  type     = "CNAME"
  data     = "${trimprefix(scaleway_container.admin_console.public_endpoint, "https://")}."
  ttl      = 3600
}

resource "scaleway_container_domain" "console" {
  region       = local.region
  container_id = scaleway_container.admin_console.id
  hostname     = local.host

  depends_on = [scaleway_domain_record.console]
}

output "address" {
  value = "https://${local.host}/admin-console/"
}
