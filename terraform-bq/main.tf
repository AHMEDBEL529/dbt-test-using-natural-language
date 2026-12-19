variable "gcp_project_id" {
  type        = string
  description = "Target GCP project ID"
}

provider "google" {
  project = var.gcp_project_id
}

# Enable required GCP APIs
resource "google_project_service" "iam" {
  project = var.gcp_project_id
  service = "iam.googleapis.com"
}

resource "google_project_service" "cloud_resource_manager" {
  project = var.gcp_project_id
  service = "cloudresourcemanager.googleapis.com"
}

resource "google_project_service" "bigquery" {
  project = var.gcp_project_id
  service = "bigquery.googleapis.com"
}

# Create the BigQuery Dataset
resource "google_bigquery_dataset" "mydataset" {
  dataset_id = "mydataset"
  project    = var.gcp_project_id
  location   = "US"
}

# Create a Service Account for dbt/BigQuery
resource "google_service_account" "bq_service_account" {
  account_id   = "my-bq-service-account"
  display_name = "BigQuery Service Account"
}

# Assign BigQuery roles to the Service Account
resource "google_project_iam_member" "data_editor" {
  project = var.gcp_project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:${google_service_account.bq_service_account.email}"
}

resource "google_project_iam_member" "job_user" {
  project = var.gcp_project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.bq_service_account.email}"
}

# Create and save the Service Account Key locally (gitignored)
resource "google_service_account_key" "key" {
  service_account_id = google_service_account.bq_service_account.id
  public_key_type    = "TYPE_X509_PEM_FILE"
  private_key_type   = "TYPE_GOOGLE_CREDENTIALS_FILE"
}

resource "local_file" "keyfile" {
  content         = base64decode(google_service_account_key.key.private_key)
  filename        = "${path.module}/my-bq-service-account-key.json"
  file_permission = "0600"
}

output "service_account_key_file" {
  description = "Path to the generated service account key file"
  value       = local_file.keyfile.filename
}
