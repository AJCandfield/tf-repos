variable "monthly_limit" {
  description = "In euro, for the whole organization. Scaleway tracks it, but does not stop anything."
  type        = number
}

# The name is unique across all of Scaleway. On its own because the first image must be pushed before a container can use it.
resource "scaleway_registry_namespace" "website" {
  name        = "ajc-website-business"
  description = "Images of the public demos"
}

resource "scaleway_billing_budget" "all" {
  consumption_limit = var.monthly_limit
}

output "endpoint" {
  description = "Where to push the images."
  value       = scaleway_registry_namespace.website.endpoint
}
