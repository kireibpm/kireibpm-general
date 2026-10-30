#!/usr/bin/env bash
# Briefing stanu KireiBPM. Użycie: kirei-briefing.sh [--hook]
# Bez flagi: czytelny tekst. Z --hook: JSON dla VS Code SessionStart (additionalContext).
set -uo pipefail

ROOT="${KIREI_ROOT:-$HOME/kireibpm}"
GENERAL="$ROOT/kireibpm-general"
CLONES="$ROOT/kireibpm-org-clone"
HISTORY="$GENERAL/history.md"
MODE="${1:-plain}"

# Pliki generowane przez IDE – nie liczą się jako realna praca.
IDE_NOISE='(\.project$|\.settings/|\.DS_Store$|\.classpath$)'

out=""
emit() { out+="$1"$'\n'; }

emit "=== KireiBPM briefing $(date +%F) ==="

if [[ -f "$HISTORY" ]]; then
  last_date=$(grep -oE '^20[0-9]{2}-[0-9]{2}-[0-9]{2}' "$HISTORY" | sort | tail -1)
  emit "Kronika: ostatni wpis $last_date; 3 najnowsze (skrócone):"
  while IFS= read -r l; do emit "  $l"; done < <(grep -E "^${last_date%-*}" "$HISTORY" | tail -n 3 | cut -c1-220)
else
  last_date="1970-01-01"
  emit "UWAGA: brak $HISTORY"
fi

emit ""
emit "Repo z realnymi niezacommitowanymi zmianami (bez szumu IDE):"
any_dirty=0
for d in "$CLONES"/*/; do
  d=${d%/}; [[ -d "$d/.git" ]] || continue
  real=$(git -C "$d" status --porcelain 2>/dev/null | awk '{print $2}' | grep -Ev "$IDE_NOISE" | wc -l | tr -d ' ')
  noise=$(git -C "$d" status --porcelain 2>/dev/null | awk '{print $2}' | grep -E "$IDE_NOISE" | wc -l | tr -d ' ')
  if (( real > 0 )); then
    any_dirty=1
    emit "  $(basename "$d"): realne=$real szum_ide=$noise"
  fi
done
(( any_dirty == 0 )) && emit "  brak"

emit ""
emit "Commity nowsze niż ostatni wpis kroniki ($last_date) – luka do opisania:"
any_gap=0
for d in "$CLONES"/*/; do
  d=${d%/}; [[ -d "$d/.git" ]] || continue
  c=$(git -C "$d" log -1 --format='%h %ad %s' --date=short 2>/dev/null)
  cd_=$(echo "$c" | awk '{print $2}')
  if [[ "$cd_" > "$last_date" ]]; then
    any_gap=1
    emit "  $(basename "$d"): $(echo "$c" | cut -c1-100)"
  fi
done
(( any_gap == 0 )) && emit "  brak"

emit ""
if [[ -d "$CLONES/kireibpm-general/.git" ]]; then
  a=$(git -C "$GENERAL" rev-parse --short HEAD 2>/dev/null)
  b=$(git -C "$CLONES/kireibpm-general" rev-parse --short HEAD 2>/dev/null)
  if [[ "$a" == "$b" ]]; then
    emit "kireibpm-general: obie kopie zsynchronizowane ($a)"
  else
    emit "kireibpm-general: kanoniczna=$a, lustro w org-clone=$b (ROZJAZD – push/pull przed pracą)"
  fi
fi
gd=$(git -C "$GENERAL" status --porcelain 2>/dev/null | grep -v '.DS_Store' | wc -l | tr -d ' ')
emit "kireibpm-general niezacommitowane: $gd"

emit ""
emit "Toolchain: $(java -version 2>&1 | head -1) | $(/opt/homebrew/bin/mvn -v 2>/dev/null | head -1) | node $(node -v 2>/dev/null)"
emit "Otwarte TODO: $(ls "$GENERAL"/todo-*.md 2>/dev/null | xargs -n1 basename 2>/dev/null | tr '\n' ' ')"

if [[ "$MODE" == "--hook" ]]; then
  python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.stdin.read()}}))' <<<"$out"
else
  printf '%s' "$out"
fi
