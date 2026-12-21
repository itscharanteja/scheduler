# Source (don't execute) this in your own terminal tab to build a database URL safely:
#
#   source scripts/staging/set-db-url.sh STAGING_DB_URL
#   source scripts/staging/set-db-url.sh LIVE_DB_URL
#
# It asks for the project ref and password (hidden), URL-encodes the password, exports
# the variable in the current shell only, and tests the connection. Nothing is written
# to disk and the password is never printed. Works in zsh and bash.

_set_db_url() {
  var_name="${1:-STAGING_DB_URL}"
  printf "Project ref for %s (only the id, no https://): " "$var_name"
  read -r ref
  ref="${ref#https://}"; ref="${ref%.supabase.co}"
  printf "Database password (hidden): "
  read -rs pw
  printf "\n"
  if [ -z "$ref" ] || [ -z "$pw" ]; then
    echo "Ref or password was empty. Nothing was set."
    unset ref pw var_name
    return 1
  fi
  encoded=$(printf %s "$pw" | python3 -c 'import sys,urllib.parse as u;print(u.quote(sys.stdin.read(),safe=""))')
  url="postgresql://postgres:${encoded}@db.${ref}.supabase.co:5432/postgres"
  export "$var_name=$url"
  echo "Set $var_name  (host: db.${ref}.supabase.co)"
  printf "Testing connection… "
  if db=$(psql "$url" -Atc "select current_database()" 2>&1); then
    echo "OK ($db)"
  else
    echo "FAILED"
    echo "$db" | sed -E 's#postgresql://[^ ]*#<url hidden>#g' | head -3
  fi
  unset ref pw encoded url db var_name
}
_set_db_url "$@"
unset -f _set_db_url
