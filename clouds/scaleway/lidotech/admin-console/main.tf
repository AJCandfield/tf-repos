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

variable "mail" {
  description = "How to send e-mails."
  type        = object({ host = string, port = number, user = string, password = string, from = string })
  sensitive   = true
}

variable "image_tag" {
  type = string
}

locals {
  domain = "lidotech.it"
  host   = "console.${local.domain}"
}

resource "scaleway_container_namespace" "admin_console" {
  name       = "lidotech-admin-console"
  project_id = var.project_id
}

# Anyone can reach the sign-in page. Everything after it asks for the owner's e-mail and password.
resource "scaleway_container" "admin_console" {
  name                   = "admin-console"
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
    SMTP_HOST   = nonsensitive(var.mail.host)
    SMTP_PORT   = nonsensitive(var.mail.port)
    SMTP_USER   = nonsensitive(var.mail.user)
    SMTP_FROM   = nonsensitive(var.mail.from)
  }

  secret_environment_variables = {
    DATABASE_URL  = var.database_url
    SMTP_PASSWORD = var.mail.password
  }
}

# Any request wakes the server, which then does the work of the day by itself.
resource "scaleway_container_cron" "daily" {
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
  container_id = scaleway_container.admin_console.id
  hostname     = local.host

  depends_on = [scaleway_domain_record.console]
}

output "address" {
  value = "https://${local.host}/admin-console/"
}
