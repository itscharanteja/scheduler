# Staging environment

Purpose: test risky changes (migrations, auth, kiosk) without touching the live customer workspace.
Staging holds **structure only** (cloned from live) plus fake seed data. No real employee data.

## Why it can't be built from the repo alone
`chat_channels`, `chat_messages` and `inventory` are used by the code but created in no migration,
so the live schema is cloned instead (`scripts/staging/dump-live-schema.sh`).

## One-time setup

### 1. Create the staging Supabase project (dashboard)
1. supabase.com → New project. Name: `skift-staging`. **Region: EU (Stockholm `eu-north-1`)**, same as production should be.
2. Set a database password and keep it in your password manager.
3. Authentication → URL Configuration: add `http://localhost:3100/**` (and later the preview URL) to Redirect URLs.
4. Collect from Project Settings: Project URL, `anon` key, `service_role` key, JWT secret, and the database connection string (URI, direct connection).

### 2. Clone the structure
Passwords stay in your shell. Do not paste them into chat or commit them.

```bash
export LIVE_DB_URL='postgresql://postgres:<live-password>@db.<live-ref>.supabase.co:5432/postgres'
export STAGING_DB_URL='postgresql://postgres:<staging-password>@db.<staging-ref>.supabase.co:5432/postgres'

./scripts/staging/dump-live-schema.sh                       # read-only on live
STAGING_CONFIRM=yes ./scripts/staging/restore-to-staging.sh # refuses live host / non-empty target
```

If the dump says `pg_dump` is older than the server: `brew install postgresql@<server major>` and put it first on `PATH` as the script prints.

The dump also writes `scripts/staging/out/live-policies.tsv` and `live-rls-enabled.tsv`: the real RLS state, needed for the tenant-RLS work.

### 3. Create the admin user
1. Supabase (staging) → Authentication → Users → Add user, tick **Auto Confirm User**.
2. `psql "$STAGING_DB_URL" -v admin_email='you+staging@example.com' -f scripts/staging/make-admin.sql`

### 4. Run the app against staging (no Vercel needed)
```bash
cp scripts/staging/env.staging.example .env.staging   # fill in; gitignored
./scripts/staging/run-local-on-staging.sh             # http://localhost:3100
```
The script refuses to start if `.env.staging` points at the same project as `.env.local`.

### 5. Test the kiosk
1. Sign in at http://localhost:3100 as the staging admin → Attendance → Kiosk devices → create a link → open it in a private window → Generate PINs → punch as "Tess Tester".
2. Automated check (needs an admin session cookie copied from devtools → Network → any `/api` request → `Cookie` header):

```bash
BASE_URL=http://localhost:3100 \
ADMIN_COOKIE='<cookie header>' \
LOCATION_ID=22222222-2222-4222-8222-222222222222 \
TEST_EMPLOYEE_ID=44444444-4444-4444-8444-444444444402 \
STAGING_CONFIRM=yes ./tests/test-kiosk-staging.sh
```

## Optional: hosted staging (Vercel preview)
Push the branch, then add the same variables as `.env.staging` in Vercel → Settings → Environment Variables with scope **Preview** only, restricted to that branch. Never give Preview the live keys.

## Promoting to production
Only after the staging pass is clean: apply `022_kiosk_devices.sql` to live, generate PINs, re-pair each tablet.
