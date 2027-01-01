variable "files" {
  description = "Folder with the built site, from \"just site\" in website-business."
  type        = string

  validation {
    condition     = fileexists("${var.files}/it/index.html")
    error_message = "Build the site first: \"just site\" in website-business."
  }
}

locals {
  files = fileset(var.files, "**")
  types = {
    html  = "text/html; charset=utf-8"
    css   = "text/css; charset=utf-8"
    js    = "text/javascript; charset=utf-8"
    svg   = "image/svg+xml"
    webp  = "image/webp"
    woff2 = "font/woff2"
  }
}

# Apart from the demos, so that neither can touch the other.
resource "scaleway_account_project" "lidotech" {
  name        = "lidotech"
  description = "The business's own site"
}

# The name is part of the address and unique across all of Scaleway.
resource "scaleway_object_bucket" "site" {
  name       = "lidotech-site"
  project_id = scaleway_account_project.lidotech.id
}

resource "scaleway_object_bucket_website_configuration" "site" {
  bucket     = scaleway_object_bucket.site.name
  project_id = scaleway_account_project.lidotech.id

  index_document {
    suffix = "index.html"
  }
}

# Every file is meant to be read by anyone. The list of the files is not.
resource "scaleway_object" "site" {
  for_each = local.files

  bucket       = scaleway_object_bucket.site.name
  project_id   = scaleway_account_project.lidotech.id
  key          = each.value
  file         = "${var.files}/${each.value}"
  hash         = filemd5("${var.files}/${each.value}")
  visibility   = "public-read"
  content_type = local.types[reverse(split(".", each.value))[0]]
}

output "address" {
  value = "https://${scaleway_object_bucket_website_configuration.site.website_endpoint}"
}

output "project_id" {
  description = "The project that the admin console shares with the site."
  value       = scaleway_account_project.lidotech.id
}
