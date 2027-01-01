# The site at its own address. The bucket cannot have a certificate for it, so Edge Services stands in front.
locals {
  domain = "lidotech.it"
  # These only lead to www.
  redirected = toset(["lidotech.it", "lidotech.eu"])
}

resource "scaleway_edge_services_plan" "site" {
  name       = "starter"
  project_id = scaleway_account_project.lidotech.id
}

resource "scaleway_edge_services_pipeline" "site" {
  name       = "site"
  project_id = scaleway_account_project.lidotech.id

  depends_on = [scaleway_edge_services_plan.site]
}

resource "scaleway_edge_services_backend_stage" "site" {
  pipeline_id = scaleway_edge_services_pipeline.site.id
  project_id  = scaleway_account_project.lidotech.id

  s3_backend_config {
    bucket_name   = scaleway_object_bucket.site.name
    bucket_region = "it-mil"
    is_website    = true
  }

  depends_on = [scaleway_object_bucket_website_configuration.site]
}

resource "scaleway_edge_services_tls_stage" "site" {
  pipeline_id         = scaleway_edge_services_pipeline.site.id
  project_id          = scaleway_account_project.lidotech.id
  backend_stage_id    = scaleway_edge_services_backend_stage.site.id
  managed_certificate = true

  # The certificate is only given to an address that already leads here.
  depends_on = [scaleway_domain_record.www]
}

resource "scaleway_edge_services_dns_stage" "site" {
  pipeline_id  = scaleway_edge_services_pipeline.site.id
  project_id   = scaleway_account_project.lidotech.id
  tls_stage_id = scaleway_edge_services_tls_stage.site.id
  fqdns        = ["www.${local.domain}"]
}

resource "scaleway_edge_services_head_stage" "site" {
  pipeline_id   = scaleway_edge_services_pipeline.site.id
  head_stage_id = scaleway_edge_services_dns_stage.site.id
}

resource "scaleway_domain_record" "www" {
  dns_zone = local.domain
  name     = "www"
  type     = "CNAME"
  data     = "${scaleway_edge_services_pipeline.site.id}.svc.edge.scw.cloud."
  ttl      = 3600
}

# Edge Services does not take a bare domain. This sleeps when unused, so it costs nothing.
resource "scaleway_container_namespace" "site" {
  name       = "lidotech-site"
  project_id = scaleway_account_project.lidotech.id
}

resource "scaleway_container" "redirect" {
  name                   = "redirect"
  namespace_id           = scaleway_container_namespace.site.id
  image                  = "docker.io/library/nginx:1.31-alpine-slim"
  port                   = 8080
  privacy                = "public"
  https_connections_only = true

  command = ["sh", "-c"]
  args = [
    "printf '%s' 'server { listen 8080; server_tokens off; return 301 https://www.${local.domain}$request_uri; }' > /etc/nginx/conf.d/default.conf && exec nginx -g 'daemon off;'",
  ]

  cpu_limit          = 70
  memory_limit_bytes = 128000000
  min_scale          = 0
  max_scale          = 1
}

resource "scaleway_domain_record" "redirected" {
  for_each = local.redirected

  dns_zone = each.value
  name     = ""
  type     = "ALIAS"
  data     = "${trimprefix(scaleway_container.redirect.public_endpoint, "https://")}."
  ttl      = 3600
}

resource "scaleway_container_domain" "redirected" {
  for_each = local.redirected

  container_id = scaleway_container.redirect.id
  hostname     = each.value

  depends_on = [scaleway_domain_record.redirected]
}
