#!/bin/bash
# Read-only: dumps the STRUCTURE (tables, policies, functions, triggers) of the live
# `public` schema to scripts/staging/out/live-schema.sql. No rows are exported, so no
# customer or employee data ever reaches staging.
#
#   LIVE_DB_URL='postgresql://postgres:<password>@db.<ref>.supabase.co:5432/postgres' \
#     ./scripts/staging/dump-live-schema.sh
#
# Get the URL from Supabase → Project Settings → Database → Connection string (URI).
# Keep the password in your shell only; never paste it into chat or commit it.

set -euo pipefail

: "${LIVE_DB_URL:?set LIVE_DB_URL (live project connection string)}"
OUT_DIR="$(cd "$(dirname "$0")" && pwd)/out"
mkdir -p "$OUT_DIR"

server_num=$(psql "$LIVE_DB_URL" -Atc "show server_version_num")
server_major=$((server_num / 10000))
dump_major=$(pg_dump --version | grep -oE '[0-9]+' | head -1)
echo "Live server: PostgreSQL $server_major   local pg_dump: $dump_major"
if [ "$dump_major" -lt "$server_major" ]; then
  echo "pg_dump is older than the server and will refuse to dump."
  echo "Install a matching client, e.g.:  brew install postgresql@$server_major"
  echo "then put it first on PATH:        export PATH=\"/opt/homebrew/opt/postgresql@$server_major/bin:\$PATH\""
  exit 1
fi

pg_dump "$LIVE_DB_URL" \
  --schema-only --schema=public \
  --no-owner --no-privileges --no-comments \
  -f "$OUT_DIR/live-schema.sql"

# Same output as a policy/table inventory you can read before writing RLS (Workstream C).
psql "$LIVE_DB_URL" -At -F $'\t' -c \
  "select tablename, policyname, roles, cmd, qual, with_check from pg_policies where schemaname='public' order by 1,2" \
  > "$OUT_DIR/live-policies.tsv"
psql "$LIVE_DB_URL" -At -F $'\t' -c \
  "select c.relname, c.relrowsecurity from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relkind='r' order by 1" \
  > "$OUT_DIR/live-rls-enabled.tsv"

echo "Wrote:"
ls -1 "$OUT_DIR"
echo "Tables: $(grep -c '^CREATE TABLE' "$OUT_DIR/live-schema.sql")   Policies: $(wc -l < "$OUT_DIR/live-policies.tsv" | tr -d ' ')"
