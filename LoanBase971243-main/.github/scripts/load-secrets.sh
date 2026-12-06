#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${GITHUB_WORKSPACE:-$(cd "$(dirname "$0")/../.." && pwd)}"
SECRETS_PATH="${1:-${ROOT_DIR}/secrets.json}"
: "${GITHUB_ENV:=$(mktemp -t github_env)}"

if [ ! -f "$SECRETS_PATH" ]; then
  echo "::error::Missing secrets file at ${SECRETS_PATH}" >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "::error::jq is required to read ${SECRETS_PATH}" >&2
  exit 1
fi

read_required() {
  local key="$1"
  local value
  value=$(jq -er --arg key "$key" 'if has($key) and .[$key] != null then .[$key] else empty end' "$SECRETS_PATH") || {
    echo "::error::Missing \"${key}\" in ${SECRETS_PATH}" >&2
    exit 1
  }
  printf "%s" "$value"
}

read_optional() {
  local key="$1"
  jq -r --arg key "$key" 'if has($key) and .[$key] != null then .[$key] else "" end' "$SECRETS_PATH"
}

append_env() {
  local key="$1"
  local value="$2"
  echo "${key}=${value}" >> "$GITHUB_ENV"
}

base_keys=(
  APPLE_EMAIL
  APPLE_TEAM_ID
  APP_TARGET_NAME
  APPSTORE_ISSUER_ID
  APPSTORE_KEY_ID
  IOS_BUNDLE_ID
  MATCH_REPOSITORY
)

for key in "${base_keys[@]}"; do
  append_env "$key" "$(read_required "$key")"
done

ios_build_path="$(read_optional "IOS_BUILD_PATH")"
ios_build_path="${ios_build_path:-./app_data}"
case "$ios_build_path" in
  /*) ;;
  *) ios_build_path="${ROOT_DIR%/}/${ios_build_path#./}" ;;
esac
if [ ! -d "$ios_build_path" ]; then
  echo "::error::IOS_BUILD_PATH '${ios_build_path}' not found" >&2
  exit 1
fi
append_env "IOS_BUILD_PATH" "${ios_build_path}"

match_password="$(read_optional "MATCH_PASSWORD")"
match_password="${match_password:-certificates}"
append_env "MATCH_PASSWORD" "${match_password}"

match_repo="$(read_required "MATCH_REPOSITORY")"
org_from_gh="${GITHUB_REPOSITORY%%/*}"
if [[ "$match_repo" != */* ]]; then
  if [ -z "$org_from_gh" ] || [ "$org_from_gh" = "$GITHUB_REPOSITORY" ]; then
    echo "::error::MATCH_REPOSITORY must be 'org/repo' or provide a repo name with GITHUB_REPOSITORY set" >&2
    exit 1
  fi
  match_repo="${org_from_gh}/${match_repo}"
fi

token="${GH_PAT:-}"
if [ -z "$token" ]; then
  token="$(read_optional "GH_PAT")"
fi
deploy_key="${MATCH_DEPLOY_KEY:-}"
if [ -z "$deploy_key" ]; then
  deploy_key="$(read_optional "MATCH_DEPLOY_KEY")"
fi
if [ -z "$token" ] && [ -z "$deploy_key" ]; then
  echo "::error::GH_PAT is required (or provide MATCH_DEPLOY_KEY) to access match repository" >&2
  exit 1
fi

if [ -n "$deploy_key" ]; then
  {
    printf "MATCH_DEPLOY_KEY<<EOF\n"
    printf "%s\n" "$deploy_key"
    printf "EOF\n"
  } >> "$GITHUB_ENV"
  append_env "MATCH_GIT_URL" "git@github.com:${match_repo}.git"
  append_env "GH_PAT" "$token"
elif [ -n "$token" ]; then
  append_env "GH_PAT" "$token"
  append_env "MATCH_GIT_URL" "https://${token}@github.com/${match_repo}.git"
else
  append_env "MATCH_GIT_URL" "https://github.com/${match_repo}.git"
fi

key_id="$(read_required "APPSTORE_KEY_ID")"
p8_path="${ROOT_DIR}/AuthKey_${key_id}.p8"

if [ ! -f "$p8_path" ]; then
  first_p8="$(ls "${ROOT_DIR}"/*.p8 2>/dev/null | head -n 1 || true)"
  if [ -n "$first_p8" ]; then
    p8_path="$first_p8"
  else
    echo "::error::AuthKey .p8 file not found. Expected ${p8_path}" >&2
    exit 1
  fi
fi

{
  printf "APPSTORE_P8<<EOF\n"
  cat "$p8_path"
  printf "\nEOF\n"
} >> "$GITHUB_ENV"

echo "Secrets loaded from ${SECRETS_PATH}"
