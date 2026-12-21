#!/bin/bash
# Builds the STAGING database from the dump made by dump-live-schema.sh, then applies
# the migrations that may be missing on live (019–022) and loads fake seed data.
#
#   STAGING_DB_URL='postgresql://postgres:<password>@db.<staging-ref>.supabase.co:5432/postgres' \
#   LIVE_DB_URL='<the live url, only used to refuse running against it>' \
#   STAGING_CONFIRM=yes \
#     ./scripts/staging/restore-to-staging.sh
#
# Safety: refuses to run if the target is the live host, or if the target already has
# tables in `public` (so it can never overwrite an existing database).

set -euo pipefail

: "${STAGING_DB_URL:?set STAGING_DB_URL}"
: "${LIVE_DB_URL:?set LIVE_DB_URL (used only to make sure staging is a different database)}"
[ "${STAGING_CONFIRM:-}" = "yes" ] || { echo "Set STAGING_CONFIRM=yes to confirm the target is STAGING."; exit 2; }

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DUMP="$ROOT/scripts/staging/out/live-schema.sql"
[ -f "$DUMP" ] || { echo "Missing $DUMP — run dump-live-schema.sh first."; exit 1; }

host_of() { echo "$1" | sed -E 's#^[a-z]+://[^@]*@([^:/?]+).*#\1#'; }
STAGING_HOST=$(host_of "$STAGING_DB_URL")
LIVE_HOST=$(host_of "$LIVE_DB_URL")
echo "Staging host: $STAGING_HOST"
if [ "$STAGING_HOST" = "$LIVE_HOST" ]; then
  echo "REFUSING: staging and live point at the same database host."
  exit 1
fi

existing=$(psql "$STAGING_DB_URL" -Atc "select count(*) from information_schema.tables where table_schema='public'")
if [ "$existing" != "0" ]; then
  echo "REFUSING: staging already has $existing tables in public. Use a fresh, empty project."
  exit 1
fi

echo "1/5 Restoring live structure…"
# A fresh project already has the public schema.
sed '/^CREATE SCHEMA public;$/d' "$DUMP" | psql "$STAGING_DB_URL" --single-transaction -v ON_ERROR_STOP=1 -q -f -

echo "2/5 Applying migrations that may be missing on live…"
apply_if_missing() { # table file
  if [ "$(psql "$STAGING_DB_URL" -Atc "select to_regclass('public.$1') is not null")" = "f" ]; then
    echo "   applying $2"
    psql "$STAGING_DB_URL" -v ON_ERROR_STOP=1 -q -f "$ROOT/supabase/migrations/$2"
  else
    echo "   $2 already present"
  fi
}
apply_if_missing custom_forms   019_custom_forms.sql
apply_if_missing weather_cache  020_weather_cache.sql
apply_if_missing allowed_users  021_allowed_users.sql
echo "   applying 022_kiosk_devices.sql"
psql "$STAGING_DB_URL" -v ON_ERROR_STOP=1 -q -f "$ROOT/supabase/migrations/022_kiosk_devices.sql"

echo "3/5 Recreating the auth.users signup trigger (lives outside the public schema)…"
psql "$STAGING_DB_URL" -v ON_ERROR_STOP=1 -q <<'SQL'
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
SQL

echo "4/5 Loading fake seed data…"
psql "$STAGING_DB_URL" -v ON_ERROR_STOP=1 -q -f "$ROOT/scripts/staging/seed-staging.sql"

echo "5/5 Summary"
psql "$STAGING_DB_URL" -At -c "select 'tables', count(*) from information_schema.tables where table_schema='public' union all select 'employees', count(*) from public.employees union all select 'kiosk_devices table', count(*) from public.kiosk_devices"
echo "Done. Next: create the admin user, then run scripts/staging/make-admin.sql (see docs/staging.md)."
