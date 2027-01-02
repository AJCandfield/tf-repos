# What the admin console needs before it can start: the image is pushed and the tables are made in between.
variable "project_id" {
  type = string
}

resource "scaleway_registry_namespace" "lidotech" {
  name        = "ajc-lidotech"
  description = "Images of the admin console"
  project_id  = var.project_id
  region      = "fr-par"
}

# Real customers' data. It sleeps when unused, and exists only in Paris. Scaleway keeps its daily copies for a week.
resource "scaleway_sdb_sql_database" "admin_console" {
  name       = "admin-console"
  project_id = var.project_id
  region     = "fr-par"
  min_cpu    = 0
  max_cpu    = 1

  lifecycle {
    prevent_destroy = true
  }
}

# The server's own login: it reads and writes rows, and cannot change the tables or anything else.
resource "scaleway_iam_application" "server" {
  name        = "lidotech-admin-console"
  description = "The admin console's server, for its database only"
}

resource "scaleway_iam_policy" "server" {
  name           = "lidotech-admin-console"
  application_id = scaleway_iam_application.server.id

  rule {
    project_ids          = [var.project_id]
    permission_set_names = ["ServerlessSQLDatabaseDataReadWrite"]
  }
}

resource "scaleway_iam_api_key" "server" {
  application_id     = scaleway_iam_application.server.id
  default_project_id = var.project_id
  description        = "Password of the admin console's server for its database"

  # A year is what Scaleway gives. Before this day set a later one, then apply here and in ../admin-console:
  # the console cannot reach its data with an expired key.
  expires_at = "2028-01-01T18:55:30Z"
}

output "registry" {
  value = scaleway_registry_namespace.lidotech.endpoint
}

output "database_url" {
  value = format(
    "postgres://%s:%s@%s:5432/%s?sslmode=verify-full",
    scaleway_iam_application.server.id,
    scaleway_iam_api_key.server.secret_key,
    regex("//(?:[^@/]*@)?([^:/?]+)", scaleway_sdb_sql_database.admin_console.endpoint)[0],
    scaleway_sdb_sql_database.admin_console.name,
  )
  sensitive = true
}
