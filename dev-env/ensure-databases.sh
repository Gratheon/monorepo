#!/usr/bin/env bash
# Creates the databases used by the local stack if they are missing. Runs on every `just start-storage`,
# so it also fixes an existing postgres volume (docker-entrypoint-initdb.d only runs on an empty volume).
set -euo pipefail

DEV_ENV="$(cd "$(dirname "$0")" && pwd)"
COMPOSE=(docker compose -f "$DEV_ENV/docker-compose.yml")
DATABASES=(swarm_api image_splitter user_cycle schema_registry)

psql_admin() {
	"${COMPOSE[@]}" exec -T postgres psql -U test -d postgres -v ON_ERROR_STOP=1 "$@"
}

for db in "${DATABASES[@]}"; do
	exists="$(psql_admin -Atc "SELECT 1 FROM pg_database WHERE datname = '$db'")"
	if [ "$exists" = "1" ]; then
		echo "exists:  $db"
	else
		psql_admin -c "CREATE DATABASE $db" >/dev/null
		echo "created: $db"
	fi
done
