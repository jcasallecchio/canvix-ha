#!/bin/sh
set -eu
umask 077

DATA_DIR=/data/postgres
PGDATA="$DATA_DIR/data"
PG_CTL=/usr/lib/postgresql/17/bin/pg_ctl
INITDB=/usr/lib/postgresql/17/bin/initdb
PSQL=/usr/lib/postgresql/17/bin/psql
mkdir -p "$DATA_DIR" /var/run/postgresql
chown postgres:postgres "$DATA_DIR" /var/run/postgresql
chmod 0700 "$DATA_DIR"

if [ ! -s /data/.db-password ]; then
  od -An -N32 -tx1 /dev/urandom | tr -d ' \n' > /data/.db-password
  chmod 0600 /data/.db-password
fi
DB_PASSWORD=$(cat /data/.db-password)
case "$DB_PASSWORD" in
  *[!0-9a-f]*|'') echo '[canvix] invalid internal database credential file' >&2; exit 1 ;;
esac

if [ ! -s "$PGDATA/PG_VERSION" ]; then
  install -d -o postgres -g postgres -m 0700 "$PGDATA"
  gosu postgres "$INITDB" -D "$PGDATA" -E UTF8 --locale=C --auth-local=trust --auth-host=scram-sha-256
fi

if ! grep -q '^listen_addresses' "$PGDATA/postgresql.conf"; then
  printf "\nlisten_addresses = '127.0.0.1'\nmax_connections = 60\nshared_buffers = '128MB'\n" >> "$PGDATA/postgresql.conf"
fi
gosu postgres "$PG_CTL" -D "$PGDATA" -l "$DATA_DIR/postgresql.log" -w -t 60 start

stop_all() {
  code=${1:-$?}
  trap - TERM INT EXIT
  if [ -n "${APP_PID:-}" ]; then
    kill -TERM "$APP_PID" 2>/dev/null || true
    wait "$APP_PID" 2>/dev/null || true
  fi
  gosu postgres "$PG_CTL" -D "$PGDATA" -m fast -w stop >/dev/null 2>&1 || true
  exit "$code"
}
trap 'stop_all 0' TERM INT
trap 'stop_all $?' EXIT

if gosu postgres "$PSQL" -d postgres -Atqc "SELECT 1 FROM pg_roles WHERE rolname='canvix'" | grep -q 1; then
  role_sql="ALTER ROLE canvix WITH LOGIN PASSWORD '$DB_PASSWORD';"
else
  role_sql="CREATE ROLE canvix WITH LOGIN PASSWORD '$DB_PASSWORD';"
fi
sql_file=$(mktemp /run/canvix-role.XXXXXX)
printf '%s\n' "$role_sql" > "$sql_file"
chown postgres:postgres "$sql_file"
chmod 0600 "$sql_file"
gosu postgres "$PSQL" -d postgres -v ON_ERROR_STOP=1 -f "$sql_file" >/dev/null
rm -f "$sql_file"
if ! gosu postgres "$PSQL" -d postgres -Atqc "SELECT 1 FROM pg_database WHERE datname='canvix'" | grep -q 1; then
  gosu postgres /usr/bin/createdb -O canvix canvix
fi

export DATABASE_URL="postgresql://canvix:${DB_PASSWORD}@127.0.0.1:5432/canvix?sslmode=disable"
unset DB_PASSWORD role_sql
export CANVIX_SECURE_COOKIE=false
export HOSTNAME=0.0.0.0 PORT=3000
if [ -f /data/options.json ]; then
  load_option() {
    key=$1
    env_name=$2
    value=$(node -e 'const o=require("/data/options.json"); const v=o[process.argv[1]]; if (v !== undefined && v !== null) process.stdout.write(String(v))' "$key")
    if [ -n "$value" ]; then export "$env_name=$value"; fi
  }
  load_option secure_cookie CANVIX_SECURE_COOKIE
  load_option zai_base_url ZAI_BASE_URL
  load_option zai_api_key ZAI_API_KEY
  load_option pexels_api_key PEXELS_API_KEY
  load_option pixabay_api_key PIXABAY_API_KEY
  load_option freesound_api_key FREESOUND_API_KEY
fi

echo '[canvix] applying database migrations'
gosu canvix /opt/migrate/node_modules/.bin/prisma migrate deploy --schema /app/prisma/schema.prisma
echo '[canvix] starting web application on port 3000'
cd /app
gosu canvix node server.js &
APP_PID=$!
set +e
wait "$APP_PID"
APP_STATUS=$?
set -e
stop_all "$APP_STATUS"
