#!/usr/bin/env bash

if [ -z "${BASH_VERSION-}" ]; then
  echo "This script requires Bash. Re-running with Bash..." >&2
  exec /usr/bin/env bash "$0" "$@"
fi

set -euo pipefail

DOMAIN="${DOMAIN:-p2.kireibpm.org}"
P2_VERSION="${P2_VERSION:-4.30}"
UPSTREAM_BASE_URL="${UPSTREAM_BASE_URL:-https://update-site.bonitasoft.com/p2}"
BASE_DIR="${BASE_DIR:-/opt/p2}"
KEEP_RELEASES="${KEEP_RELEASES:-2}"

PUBLIC_DIR="$BASE_DIR/public"
RELEASES_DIR="$BASE_DIR/releases"
STAGING_DIR="$BASE_DIR/staging"
PUBLIC_VERSION_LINK="$PUBLIC_DIR/bonita/$P2_VERSION"

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

fail() {
  log "ERROR: $*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || fail "Missing required command: $1"
}

validate_mirror() {
  local repository_dir="$1"
  local artifact_count

  [[ -s "$repository_dir/content.jar" ]] || fail "Missing or empty content.jar"
  [[ -s "$repository_dir/artifacts.jar" ]] || fail "Missing or empty artifacts.jar"
  [[ -d "$repository_dir/features" ]] || fail "Missing features directory"
  [[ -d "$repository_dir/plugins" ]] || fail "Missing plugins directory"

  unzip -tq "$repository_dir/content.jar" >/dev/null
  unzip -tq "$repository_dir/artifacts.jar" >/dev/null

  artifact_count="$(find "$repository_dir/features" "$repository_dir/plugins" -type f | wc -l)"
  (( artifact_count >= 2000 )) || fail "Mirror has only $artifact_count feature/plugin files"

  log "Mirror validation passed: $artifact_count feature/plugin files"
}

sync_mirror() {
  require_command find
  require_command unzip
  require_command wget

  local timestamp
  local work_dir
  local release_dir
  local source_url
  local -a old_releases=()

  timestamp="$(date -u '+%Y%m%dT%H%M%SZ')"
  work_dir="$STAGING_DIR/bonita-$P2_VERSION-$timestamp"
  release_dir="$RELEASES_DIR/bonita-$P2_VERSION-$timestamp"
  source_url="$UPSTREAM_BASE_URL/$P2_VERSION/"

  install -d -m 0755 "$PUBLIC_DIR/bonita" "$RELEASES_DIR" "$STAGING_DIR"
  rm -rf "$work_dir"
  install -d -m 0755 "$work_dir"
  trap "rm -rf '$work_dir'" EXIT

  log "Downloading $source_url"
  wget \
    --recursive \
    --no-parent \
    --no-host-directories \
    --cut-dirs=2 \
    --reject='index.html*' \
    --execute robots=off \
    --directory-prefix="$work_dir" \
    "$source_url"

  validate_mirror "$work_dir"

  find "$work_dir" -type d -exec chmod 0755 {} +
  find "$work_dir" -type f -exec chmod 0644 {} +
  mv "$work_dir" "$release_dir"

  if [[ -e "$PUBLIC_VERSION_LINK" && ! -L "$PUBLIC_VERSION_LINK" ]]; then
    fail "$PUBLIC_VERSION_LINK exists and is not a symlink"
  fi

  ln -sfn "$release_dir" "$PUBLIC_VERSION_LINK"
  log "Activated $PUBLIC_VERSION_LINK -> $release_dir"

  mapfile -t old_releases < <(find "$RELEASES_DIR" -maxdepth 1 -mindepth 1 \
    -type d -name "bonita-$P2_VERSION-*" -printf '%T@ %p\n' | sort -nr | cut -d' ' -f2-)

  if (( ${#old_releases[@]} > KEEP_RELEASES )); then
    for release in "${old_releases[@]:KEEP_RELEASES}"; do
      log "Removing old release $release"
      rm -rf "$release"
    done
  fi

  du -sh "$release_dir"
  df -h "$BASE_DIR"
}

check_endpoint() {
  require_command curl

  local scheme="https"
  local base_url
  local metadata_file

  if ! curl -fsSIL --max-time 15 "https://$DOMAIN/bonita/$P2_VERSION/content.jar" >/dev/null; then
    scheme="http"
  fi
  base_url="$scheme://$DOMAIN/bonita/$P2_VERSION"

  for metadata_file in content.jar artifacts.jar; do
    log "Checking $base_url/$metadata_file"
    curl -fsSIL --max-time 30 "$base_url/$metadata_file" | head -n 1
  done
}

usage() {
  cat <<EOF
Usage: $0 <command>

Commands:
  sync      Download, validate, and atomically activate the P2 mirror
  validate  Validate the currently active local P2 mirror
  check     Check content.jar and artifacts.jar through HTTP/HTTPS

Optional environment variables:
  DOMAIN=$DOMAIN
  P2_VERSION=$P2_VERSION
  BASE_DIR=$BASE_DIR
  UPSTREAM_BASE_URL=$UPSTREAM_BASE_URL
  KEEP_RELEASES=$KEEP_RELEASES
EOF
}

command_name="${1:-sync}"

case "$command_name" in
  sync)
    sync_mirror
    ;;
  validate)
    validate_mirror "$PUBLIC_VERSION_LINK"
    ;;
  check)
    check_endpoint
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac