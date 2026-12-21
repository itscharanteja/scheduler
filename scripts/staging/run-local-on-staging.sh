#!/bin/bash
# Runs the app locally against the STAGING Supabase project without touching .env.local.
# Variables exported here take precedence over .env.local, so there is no file to swap
# back and no chance of leaving the app pointed at staging (or live) by accident.
#
#   cp scripts/staging/env.staging.example .env.staging   # then fill it in (gitignored)
#   ./scripts/staging/run-local-on-staging.sh

set -euo pipefail
cd "$(dirname "$0")/../.."
[ -f .env.staging ] || { echo "Create .env.staging first (see scripts/staging/env.staging.example)."; exit 1; }

set -a
# shellcheck disable=SC1091
source .env.staging
set +a

live_url=$(grep -E '^NEXT_PUBLIC_SUPABASE_URL=' .env.local 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
if [ -n "$live_url" ] && [ "$NEXT_PUBLIC_SUPABASE_URL" = "$live_url" ]; then
  echo "REFUSING: .env.staging points at the same Supabase project as .env.local (live)."
  exit 1
fi
[ "${NEXT_PUBLIC_DEMO_MODE:-false}" = "true" ] && echo "Note: demo mode is ON (simulator enabled)."

echo "Using Supabase: $NEXT_PUBLIC_SUPABASE_URL"
exec npm run dev -- -p 3100
