#!/bin/bash
# Verifies migration 023: the database refuses anonymous access.
# Read-only. Safe on staging and on live.
#
#   DB_URL="$STAGING_DB_URL" \
#   SUPABASE_URL=https://<ref>.supabase.co SUPABASE_ANON_KEY=<publishable key> \
#     ./scripts/staging/verify-anon-closed.sh
#
# Check 1 (definitive): no policy in public still applies to anon / public.
# Check 2 (behavioural): the anon key can read no rows from the sensitive tables.

set -u
: "${DB_URL:?set DB_URL}"
: "${SUPABASE_URL:?set SUPABASE_URL}"
: "${SUPABASE_ANON_KEY:?set SUPABASE_ANON_KEY}"
FAIL=0

echo "1. Policies still open to anon/public:"
OPEN=$(psql "$DB_URL" -At -F ' | ' -c "select tablename, policyname, cmd from pg_policies where schemaname='public' and (roles @> '{anon}' or roles @> '{public}') order by 1,2")
if [ -z "$OPEN" ]; then echo "   ✅ none"; else echo "$OPEN" | sed 's/^/   ❌ /'; FAIL=1; fi

echo "2. Anonymous reads through the REST API:"
for t in employees locations shifts tasks shift_logs chat_channels chat_messages inventory sales daily_sales dashboard_alerts employee_activity feed_posts custom_forms shift_checklist_templates weather_cache; do
  BODY=$(curl -s -H "apikey: $SUPABASE_ANON_KEY" -H "Authorization: Bearer $SUPABASE_ANON_KEY" "$SUPABASE_URL/rest/v1/$t?select=*&limit=1")
  if [ "$BODY" = "[]" ] || echo "$BODY" | grep -qE '"code"'; then
    echo "   ✅ $t"
  else
    echo "   ❌ $t returned data to the anon key"; FAIL=1
  fi
done

echo
[ "$FAIL" -eq 0 ] && echo "All checks passed." || echo "FAILED: anonymous access is still open."
exit $FAIL
