#!/usr/bin/env bash
# Liczy referencje legacy (org|com.bonitasoft) vs nowe (org|com.kireibpm) w plikach śledzonych przez git.
# Użycie: scan-namespace.sh <repo-dir> [scope-regex]   |   scan-namespace.sh --all
# Liczone są tylko pliki śledzone (git grep), więc target/ bin/ build/ są poza wynikiem automatycznie.
set -uo pipefail

ROOT="${KIREI_ROOT:-$HOME/kireibpm}"
CLONES="$ROOT/kireibpm-org-clone"
OLD='(org|com)\.bonitasoft'
NEW='(org|com)\.kireibpm'
EXCLUDE=(':!**/target/**' ':!**/bin/**' ':!**/build/**' ':!**/node_modules/**' ':!**/.gradle/**')

count() { # repo regex
  git -C "$1" grep -c -E -I "$2" -- . "${EXCLUDE[@]}" 2>/dev/null | awk -F: '{s+=$NF} END {print s+0}'
}

status_of() { # old new
  if (( $1 == 0 && $2 == 0 )); then echo NO_SIGNAL
  elif (( $1 == 0 )); then echo READY
  elif (( $2 == 0 )); then echo TODO
  else echo IN_PROGRESS; fi
}

scan_one() { # repo-dir scope
  local repo="$1" scope="${2:-}"
  local o n
  if [[ -n "$scope" ]]; then
    o=$(count "$repo" "${OLD}\\.${scope}"); n=$(count "$repo" "${NEW}\\.${scope}")
  else
    o=$(count "$repo" "$OLD"); n=$(count "$repo" "$NEW")
  fi
  printf '%-52s | %-12s | old=%-6s | new=%-6s\n' "$(basename "$repo")" "$(status_of "$o" "$n")" "$o" "$n"
}

if [[ "${1:-}" == "--all" ]]; then
  echo "# snapshot $(date +%F) – tracked files only, scope: all"
  for d in "$CLONES"/*/; do d=${d%/}; [[ -d "$d/.git" ]] && scan_one "$d"; done
else
  [[ -d "${1:-}" ]] || { echo "użycie: $0 <repo-dir> [scope-regex] | --all" >&2; exit 1; }
  scan_one "$1" "${2:-}"
fi
