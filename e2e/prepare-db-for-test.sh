#!/bin/bash

# This script is designed to run INSIDE the Docker container.
# It is mounted into the container and invoked via `docker exec`.

set -euo pipefail

trap 'echo "ERROR: prepare-db-for-test.sh failed at line $LINENO: $BASH_COMMAND" >&2' ERR

# Install dependencies if any are missing (Debian-based container)
if ! command -v sqlite3 &>/dev/null || ! command -v jq &>/dev/null || ! command -v curl &>/dev/null || ! command -v mkpasswd &>/dev/null; then
  apt-get update -qq && apt-get install -yqq sqlite3 jq curl whois
fi
DB_FILE="/app/backend/data/webui.db"

WEBUI_PORT="${PORT:-8085}"
WEBUI_URL="http://localhost:${WEBUI_PORT}"

# Wait for backend to be ready (it creates the database on startup) before
# fetching version or writing to DB
echo "Waiting for backend to be ready..."
for i in $(seq 1 60); do
  if curl -s "$WEBUI_URL/api/version" >/dev/null 2>&1; then
    echo "Backend is ready"
    break
  fi
  if [ "$i" -eq 60 ]; then
    echo "Backend did not become ready in time"
    exit 1
  fi
  echo "Waiting... ($i/60)"
  sleep 2
done

if [ ! -f "$DB_FILE" ]; then
  echo "Database file not found at $DB_FILE"
  exit 1
fi

VERSION=$(curl -s "$WEBUI_URL/api/version" | jq -r '.version // "unknown"')

PASSWORD="test"
PASSWORD_HASH=$(mkpasswd -m bcrypt "$PASSWORD")

echo "Preparing DB: $DB_FILE"

# Prepare database for testing
#
# Every INSERT names its columns (like the release assurance framework's
# 06-db-add-default-users.sh) so new nullable columns added by a backend
# upgrade don't break the seed. Each step runs in its own transaction with
# -bail; on failure the step name, the sqlite error, the backend version, the
# schema revision and the current schema of the affected tables are printed.

SCHEMA_REVISION=$(sqlite3 "$DB_FILE" 'SELECT version_num FROM alembic_version;' 2>/dev/null || echo "unknown")
echo "Backend version: $VERSION, schema revision: $SCHEMA_REVISION"

# Usage: run_sql "<step name>" <table>... <<SQL ... SQL
run_sql() {
  local step="$1"
  shift
  local sql output
  sql=$(cat)

  if ! output=$(printf 'BEGIN;\n%s\nCOMMIT;\n' "$sql" | sqlite3 -bail "$DB_FILE" 2>&1); then
    echo "ERROR: step '$step' failed (backend version $VERSION, schema revision $SCHEMA_REVISION)" >&2
    echo "$output" >&2
    for table in "$@"; do
      echo "--- current schema of table '$table':" >&2
      sqlite3 "$DB_FILE" ".schema \"$table\"" >&2 || true
    done
    exit 1
  fi
  echo "  OK: $step"
}

# Don't delete KNOWLEDGE and FILE here as they will be cleaned via rest to also
# clean the actual vectorDB (else we would get duplicate errors on re-runs).
# OpenAI provider settings are intentionally configured via backend API below
# to ensure runtime state is updated (not only DB state).
run_sql "truncate tables" auth user model group prompt access_grant config api_key <<SQL
DELETE FROM auth;
DELETE FROM user;
DELETE FROM model;
DELETE FROM "group";
DELETE FROM prompt;
DELETE FROM access_grant;
DELETE FROM config;
DELETE FROM api_key;
SQL

run_sql "insert test users" user <<SQL
INSERT INTO user (id, email, username, role, name, profile_image_url, profile_banner_image_url, bio, gender, date_of_birth, timezone, presence_state, status_emoji, status_message, status_expires_at, info, settings, oauth, scim, last_active_at, updated_at, created_at)
VALUES('7a9b8155-82f6-41db-920c-d1aceb024c30','test.admin@headwai.org',NULL,'admin','Test Admin','/user.png',NULL,NULL,NULL,NULL,'Europe/Vienna',NULL,NULL,NULL,NULL,'{"ui": {"version": "$VERSION"}}',NULL,NULL,NULL,1771323474,1771323474,1771323916);
INSERT INTO user (id, email, username, role, name, profile_image_url, profile_banner_image_url, bio, gender, date_of_birth, timezone, presence_state, status_emoji, status_message, status_expires_at, info, settings, oauth, scim, last_active_at, updated_at, created_at)
VALUES('8c890910-86da-4322-9cd8-19afea0b596f','test.user@headwai.org',NULL,'user','Test User','/user.png',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'{"ui": {"version": "$VERSION"}}',NULL,NULL,NULL,1771323906,1771323906,1771323906);
SQL

run_sql "insert auth records" auth <<SQL
INSERT INTO auth (id, email, password, active) VALUES('7a9b8155-82f6-41db-920c-d1aceb024c30','test.admin@headwai.org','$PASSWORD_HASH',1);
INSERT INTO auth (id, email, password, active) VALUES('8c890910-86da-4322-9cd8-19afea0b596f','test.user@headwai.org','$PASSWORD_HASH',1);
SQL

run_sql "insert public models" model <<SQL
INSERT INTO model (id, user_id, base_model_id, name, meta, params, created_at, updated_at, is_active) VALUES('gpt-4o','17a9b8155-82f6-41db-920c-d1aceb024c30',NULL,'gpt-4o','{"profile_image_url": "/static/favicon.png", "description": null, "capabilities": null}','{}',1771842399,1771842399,1);
INSERT INTO model (id, user_id, base_model_id, name, meta, params, created_at, updated_at, is_active) VALUES('gpt-4o-mini','7a9b8155-82f6-41db-920c-d1aceb024c30',NULL,'gpt-4o-mini','{"profile_image_url": "/static/favicon.png", "description": null, "capabilities": null}','{}',1771842399,1771842399,1);
INSERT INTO model (id, user_id, base_model_id, name, meta, params, created_at, updated_at, is_active) VALUES('gpt-3.5-turbo','7a9b8155-82f6-41db-920c-d1aceb024c30',NULL,'gpt-3.5-turbo','{"profile_image_url": "/static/favicon.png", "description": null, "capabilities": null}','{}',1771842399,1771842399,1);
SQL

run_sql "make models public" access_grant <<SQL
INSERT INTO access_grant (id, resource_type, resource_id, principal_type, principal_id, permission, created_at) VALUES('4c65309b-15e2-4d47-b3d3-8043a8587a23','model','gpt-3.5-turbo','user','*','read',1771842399);
INSERT INTO access_grant (id, resource_type, resource_id, principal_type, principal_id, permission, created_at) VALUES('11111111-15e2-4d47-b3d3-8043a8587a21','model','gpt-4o','user','*','read',1771842399);
INSERT INTO access_grant (id, resource_type, resource_id, principal_type, principal_id, permission, created_at) VALUES('22222222-15e2-4d47-b3d3-8043a8587a22','model','gpt-4o-mini','user','*','read',1771842399);
SQL

run_sql "insert chat bubble model" model <<SQL
INSERT INTO model (id, user_id, base_model_id, name, meta, params, created_at, updated_at, is_active) VALUES('test-admin-assistant','7a9b8155-82f6-41db-920c-d1aceb024c30','gpt-4o','Test Admin Assistant','{"profile_image_url": "/static/favicon.png", "description": null, "capabilities": {"file_context": true, "vision": true, "file_upload": true, "web_search": true, "image_generation": true, "code_interpreter": true, "citations": true, "status_updates": true, "builtin_tools": true}, "suggestion_prompts": null, "tags": [], "builtinTools": {"time": true, "memory": true, "chats": true, "notes": true, "knowledge": true, "channels": true, "web_search": true, "image_generation": true, "code_interpreter": true}}','{}',1772557393,1772557393,1);
SQL

# Open WebUI 0.14.0 and later store the SHA-256 digest of an API key and a hint
# instead of the key itself
API_KEY="sk-test-api-key"
if [ "$(printf '%s\n' "0.14.0" "$VERSION" | sort -V | head -1)" = "0.14.0" ]; then
  API_KEY_VALUE=$(printf '%s' "$API_KEY" | sha256sum | cut -d' ' -f1)
  API_KEY_DATA="'{\"hint\": \"${API_KEY:0:3}…${API_KEY: -4}\"}'"
else
  API_KEY_VALUE="$API_KEY"
  API_KEY_DATA="NULL"
fi

run_sql "insert api key for test admin" api_key <<SQL
INSERT INTO api_key (id, user_id, "key", data, expires_at, last_used_at, created_at, updated_at) VALUES('key_7a9b8155-82f6-41db-920c-d1aceb024c30','7a9b8155-82f6-41db-920c-d1aceb024c30','$API_KEY_VALUE',$API_KEY_DATA,NULL,NULL,1772705231,1772705231);
SQL

# Verify critical tables have expected data
echo "Verifying database contents..."
ERRORS=0

verify_count() {
  local table="$1"
  local expected="$2"
  local actual
  actual=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM $table;")
  if [ "$actual" -ne "$expected" ]; then
    echo "ERROR: Expected $expected rows in '$table', got $actual"
    ERRORS=$((ERRORS + 1))
  else
    echo "  OK: $table has $actual rows"
  fi
}

verify_count "user" 2
verify_count "auth" 2
verify_count "model" 4
verify_count "access_grant" 3
verify_count "api_key" 1

if [ "$ERRORS" -gt 0 ]; then
  echo "Database verification FAILED with $ERRORS error(s)"
  exit 1
fi

echo "Database verified successfully"

# Log OpenAI-related environment variables
echo ""
echo "=== OpenAI environment variables ==="
env | grep -iE 'OPENAI|ENABLE_OPENAI' | sort || echo "(no OpenAI env vars found)"

# Use internal backend URL for API calls from inside container
API_URL="$WEBUI_URL"

# Get an admin token. Open WebUI allows only 15 sign-ins per email within 3
# minutes (hard-coded), and this script runs before every test. The token is
# therefore stored in the container and reused while the backend accepts it.
# The container, and with it the token, is recreated for every test run.
ADMIN_TOKEN_FILE="/tmp/e2e-admin-token"
ADMIN_BEARER_TOKEN=""
if [ -s "$ADMIN_TOKEN_FILE" ]; then
  ADMIN_BEARER_TOKEN=$(cat "$ADMIN_TOKEN_FILE")
  if curl -s -o /dev/null --fail "$API_URL/api/v1/auths/" -H "authorization: Bearer $ADMIN_BEARER_TOKEN"; then
    echo "Reusing admin token"
  else
    echo "Stored admin token was rejected, signing in again"
    ADMIN_BEARER_TOKEN=""
  fi
fi

if [ -z "$ADMIN_BEARER_TOKEN" ]; then
  echo "Signing in as test admin..."
  if ! SIGNIN_RESPONSE=$(curl -s --fail-with-body "$API_URL/api/v1/auths/signin" \
    -H 'Content-Type: application/json' \
    --data-raw '{"email":"test.admin@headwai.org","password":"'$PASSWORD'"}' 2>&1); then
    echo "ERROR: Could not sign in as test admin: $SIGNIN_RESPONSE"
    exit 1
  fi
  ADMIN_BEARER_TOKEN=$(jq -r '.token // empty' <<<"$SIGNIN_RESPONSE")
  if [ -z "$ADMIN_BEARER_TOKEN" ]; then
    echo "ERROR: Sign-in response contains no token: $SIGNIN_RESPONSE"
    exit 1
  fi
  printf '%s' "$ADMIN_BEARER_TOKEN" >"$ADMIN_TOKEN_FILE"
fi

echo "Configuring admin settings, OpenAI connection, and cleanup..."

# Merge our overrides onto the backend's current config so newly added
# required fields (the image is the moving :main tag) don't break the POST
ADMIN_CONFIG_OVERRIDES='{"SHOW_ADMIN_DETAILS":true,"ADMIN_EMAIL":null,"WEBUI_URL":"","ENABLE_SIGNUP":false,"ENABLE_API_KEYS":true,"ENABLE_API_KEYS_ENDPOINT_RESTRICTIONS":false,"API_KEYS_ALLOWED_ENDPOINTS":"","DEFAULT_USER_ROLE":"pending","DEFAULT_GROUP_ID":"","JWT_EXPIRES_IN":"4w","ENABLE_COMMUNITY_SHARING":true,"ENABLE_MESSAGE_RATING":true,"ENABLE_FOLDERS":true,"FOLDER_MAX_FILE_COUNT":"","ENABLE_AUTOMATIONS":false,"ENABLE_CHANNELS":false,"ENABLE_CALENDAR":false,"ENABLE_MEMORIES":true,"ENABLE_NOTES":true,"ENABLE_USER_WEBHOOKS":false,"ENABLE_USER_STATUS":true,"PENDING_USER_OVERLAY_TITLE":"","PENDING_USER_OVERLAY_CONTENT":"","RESPONSE_WATERMARK":""}'

if ! CURRENT_ADMIN_CONFIG=$(curl -s --fail-with-body "$API_URL/api/v1/auths/admin/config" \
  -H "authorization: Bearer $ADMIN_BEARER_TOKEN"); then
  echo "ERROR: Could not fetch current admin config via API"
  exit 1
fi
ADMIN_CONFIG_PAYLOAD=$(jq -c --argjson overrides "$ADMIN_CONFIG_OVERRIDES" '. + $overrides' <<<"$CURRENT_ADMIN_CONFIG")

echo "Enabling API keys via admin config..."
if ADMIN_CONFIG_RESPONSE=$(curl -s --fail-with-body "$API_URL/api/v1/auths/admin/config" \
  -X 'POST' \
  -H 'Content-Type: application/json' \
  -H "authorization: Bearer $ADMIN_BEARER_TOKEN" \
  --data-raw "$ADMIN_CONFIG_PAYLOAD" 2>&1); then
  echo "Admin config updated via API"
else
  echo "ERROR: Could not update admin config via API: $ADMIN_CONFIG_RESPONSE"
  exit 1
fi

echo "Verifying API key feature is enabled..."
ENABLE_API_KEYS_CHECK=$(curl -s --fail-with-body "$API_URL/api/v1/auths/admin/config" \
  -H "authorization: Bearer $ADMIN_BEARER_TOKEN" 2>/dev/null | jq -r '.ENABLE_API_KEYS // false' 2>/dev/null)

if [ "$ENABLE_API_KEYS_CHECK" = "true" ]; then
  echo "  OK: ENABLE_API_KEYS is true"
else
  echo "ERROR: ENABLE_API_KEYS is not true"
  exit 1
fi

OPENAI_CONFIG_PAYLOAD='{"ENABLE_OPENAI_API":true,"OPENAI_API_BASE_URLS":["http://mock-llm:8000"],"OPENAI_API_KEYS":["your-secret-api-key"],"OPENAI_API_CONFIGS":{"0":{"enable":true,"tags":[],"prefix_id":"","model_ids":[],"connection_type":"external","auth_type":"bearer"}}}'
if OPENAI_CONFIG_RESPONSE=$(curl -s --fail-with-body "$API_URL/openai/config/update" \
  -X 'POST' \
  -H 'Content-Type: application/json' \
  -H "authorization: Bearer $ADMIN_BEARER_TOKEN" \
  --data-raw "$OPENAI_CONFIG_PAYLOAD" 2>&1); then
  echo "OpenAI config updated via API"
else
  echo "ERROR: Could not update OpenAI config via API: $OPENAI_CONFIG_RESPONSE"
  exit 1
fi

echo "Verifying OpenAI config via API..."
OPENAI_CONFIG_CHECK=$(curl -s --fail-with-body "$API_URL/openai/config" \
  -H "authorization: Bearer $ADMIN_BEARER_TOKEN" 2>/dev/null | jq -r '.OPENAI_API_BASE_URLS[]?' 2>/dev/null | grep -c "mock-llm" || echo "0")

if [ "$OPENAI_CONFIG_CHECK" -gt 0 ]; then
  echo "  OK: mock-llm endpoint found in OpenAI config"
else
  echo "ERROR: mock-llm endpoint not found in OpenAI config"
  exit 1
fi

# Delete all files (non-fatal)
curl -s --fail-with-body "$API_URL/api/v1/files/all" \
  -X 'DELETE' \
  -H "authorization: Bearer $ADMIN_BEARER_TOKEN" >/dev/null 2>&1 || echo "Warning: Could not delete files"

# Reset retrieval database (non-fatal)
curl -s --fail-with-body "$API_URL/api/v1/retrieval/reset/db" \
  -X 'POST' \
  -H "authorization: Bearer $ADMIN_BEARER_TOKEN" >/dev/null 2>&1 || echo "Warning: Could not reset retrieval database"

echo "API cleanup completed"

echo "Test preparation completed"
exit 0
