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

# The files are put there by "just site-publish" in website-business: Terraform cannot tell browsers how long to keep them.
removed {
  from = scaleway_object.site

  lifecycle {
    destroy = false
  }
}

output "address" {
  value = "https://${scaleway_object_bucket_website_configuration.site.website_endpoint}"
}

output "project_id" {
  description = "The project that the admin console shares with the site."
  value       = scaleway_account_project.lidotech.id
}
