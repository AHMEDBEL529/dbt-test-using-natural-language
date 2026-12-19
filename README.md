# dbt Test Using Natural Language

A **dbt Core** analytics engineering project modeling the sample MySQL `employees` database (`avg_salary_by_title`, `department_salary_stats`, `salary_growth_over_time`), complete with an automated MySQL setup script and an optional **Terraform** configuration for provisioning a GCP BigQuery target.

## Project Structure

```text
.
├── dbt_project.yml                            # dbt project configuration
├── profiles.yml                               # dbt connection profile (reads env vars)
├── models/
│   ├── sources.yml                            # Source table declarations (employees schema)
│   └── employment_models/
│       ├── avg_salary_by_title.sql            # Average salary grouped by job title
│       ├── department_salary_stats.sql        # Average & total salary per department
│       └── salary_growth_over_time.sql        # Employee salary history & tenure calculation
├── macros/
│   └── get_results.sql                        # Helper macro to query and log a model's results
├── mysql_setup_dir/
│   └── mysql_setup.sh                         # Installs MySQL & loads datacharmer/test_db
├── terraform-bq/
│   ├── main.tf                                # Optional GCP BigQuery dataset + service account IaC
│   └── terraform.tfvars.example               # Example Terraform variables
├── .env.example                               # Example MySQL environment variables
└── requirements.txt                           # Python dependencies (dbt-core, dbt-mysql)
```

## Quick Start (Local MySQL + dbt)

### 1. Clone and Configure Environment

```bash
git clone https://github.com/AHMEDBEL529/dbt-test-using-natural-language.git
cd dbt-test-using-natural-language

cp .env.example .env
# Edit .env with your desired DBT_MYSQL_PASSWORD, then export:
set -a && source .env && set +a
```

### 2. Provision MySQL & Load the Sample Database (Ubuntu/Debian)

```bash
chmod +x ./mysql_setup_dir/mysql_setup.sh
./mysql_setup_dir/mysql_setup.sh
```

### 3. Install dbt and Run Models

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

dbt debug --profiles-dir .
dbt run --profiles-dir .
```

## Optional: Provision BigQuery with Terraform

```bash
cd terraform-bq
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your gcp_project_id

terraform init
terraform plan
terraform apply
```

To tear down the GCP resources afterward:

```bash
terraform destroy
```
