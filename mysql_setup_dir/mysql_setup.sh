#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DBT_MYSQL_USER="${DBT_MYSQL_USER:-dbt_user}"
DBT_MYSQL_PASSWORD="${DBT_MYSQL_PASSWORD:-your_password}"

log() {
  echo "=================="
  echo "$1"
  echo "=================="
}

log "Updating package lists & installing MySQL server"
sudo apt-get update
sudo apt-get install -y mysql-server

log "Starting MySQL service"
sudo systemctl start mysql

log "Cloning sample employees database (datacharmer/test_db)"
if [ ! -d "${SCRIPT_DIR}/test_db" ]; then
  git clone https://github.com/datacharmer/test_db.git "${SCRIPT_DIR}/test_db"
fi

log "Loading employees.sql into MySQL"
(cd "${SCRIPT_DIR}/test_db" && sudo mysql -u root < employees.sql)

log "Creating MySQL user '${DBT_MYSQL_USER}' for dbt"
sudo mysql -u root -e "CREATE USER IF NOT EXISTS '${DBT_MYSQL_USER}'@'localhost' IDENTIFIED BY '${DBT_MYSQL_PASSWORD}';"
sudo mysql -u root -e "GRANT ALL PRIVILEGES ON *.* TO '${DBT_MYSQL_USER}'@'localhost' WITH GRANT OPTION;"
sudo mysql -u root -e "FLUSH PRIVILEGES;"

log "MySQL setup complete!"
