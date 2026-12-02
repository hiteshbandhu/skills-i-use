#!/usr/bin/env bash
# Scan a skill folder for private or copied material before it goes to a public
# repository. Read-only.
#
# Usage:
#   privacy-check.sh SKILL_DIR [-d DENYLIST] [-t TRANSCRIPT_DIR]
#
# FAIL (blocks publishing):
#   home-folder paths, email addresses (except noreply and example domains),
#   secrets and private keys, private IPs and internal hostnames,
#   deny-list terms, a missing deny-list file, transcript or caption files,
#   quotations of 15 or more words in .md files, and (with -t) any run of 15 words copied
#   from a transcript.
# WARN (review each one):
#   "internal", "confidential", "proprietary", "NDA", "stealth", "do not share".
#
# Deny-list: one term per line, "#" starts a comment, matched case-insensitively.
# Read from -d, else $LFY_DENYLIST, else ~/.config/learn-from-youtube/denylist.txt.
# An empty file is fine; a missing one fails, so nobody publishes unchecked.
#
# Exit: 0 no FAIL, 1 at least one FAIL or a usage error.

set -uo pipefail

DIR="${1:-}"
[ -n "$DIR" ] && shift
DENY="${LFY_DENYLIST:-$HOME/.config/learn-from-youtube/denylist.txt}"
TRANSCRIPTS=""
while getopts "d:t:" opt; do
  case "$opt" in
    d) DENY="$OPTARG" ;;
    t) TRANSCRIPTS="$OPTARG" ;;
    *) DIR="" ;;
  esac
done

if [ -z "$DIR" ] || [ ! -d "$DIR" ]; then
  sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
fi

FAILS=0
WARNS=0

# Print each match as LEVEL|label|file:line:text (trimmed to 200 characters).
report() {
  local level="$1" label="$2" matches="$3"
  [ -z "$matches" ] && return
  while IFS= read -r m; do
    printf '%s|%s|%s\n' "$level" "$label" "$(echo "$m" | cut -c1-200)"
    if [ "$level" = FAIL ]; then FAILS=$((FAILS + 1)); else WARNS=$((WARNS + 1)); fi
  done <<< "$matches"
}

scan() { grep -rnIE "$@" "$DIR" 2>/dev/null; }

# Files that must never be published.
files=$(find "$DIR" \( -iname '*.vtt' -o -iname '*.srt' -o -iname '*.ttml' -o -iname '*.srv[0-9]' \
  -o -iname '*.json3' -o -type d -iname 'transcripts' -o -iname '.env*' \) -print 2>/dev/null)
report FAIL "transcript, caption, or env file" "$files"

# Home-folder paths. Placeholders such as /Users/name are fine.
report FAIL "home-folder path" "$(scan -o '(/Users/[A-Za-z0-9._-]+|/home/[A-Za-z0-9._-]+|[A-Za-z]:\\Users\\[A-Za-z0-9._-]+)' \
  | grep -vE '/(Users|home)/(you|me|name|username|USER|example)$')"
report FAIL "path under a personal tree" "$(scan '~/(Developer|Downloads|Documents|Desktop|code|src|work|projects)/')"

# Email addresses, except noreply, example domains, git@ remotes, and @2x image names.
report FAIL "email address" "$(scan -o '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' \
  | grep -viE '(noreply|no-reply)@|@(example\.(com|org|net)|users\.noreply\.github\.com)|:git@|@[0-9]x\.')"

# Secrets.
report FAIL "secret or key" "$(scan '(sk-[A-Za-z0-9_-]{20,}|(sk|rk|pk)_(live|test)_[A-Za-z0-9]{16,}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|glpat-[A-Za-z0-9_-]{20,}|npm_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]{10,}|hooks\.slack\.com/services/|AIza[0-9A-Za-z_-]{35}|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.|-----BEGIN [A-Z ]*PRIVATE KEY-----)')"

# Private network addresses and internal hostnames.
report FAIL "private IP or internal host" "$(scan '(\b10\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\b|\b192\.168\.[0-9]{1,3}\.[0-9]{1,3}\b|\b172\.(1[6-9]|2[0-9]|3[01])\.[0-9]{1,3}\.[0-9]{1,3}\b|[A-Za-z0-9-]+\.(internal|corp|intranet|lan)\b)')"

# Deny-list terms.
if [ -f "$DENY" ]; then
  while IFS= read -r term || [ -n "$term" ]; do
    term="${term%%#*}"
    term="$(echo "$term" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    [ -z "$term" ] && continue
    report FAIL "deny-list term" "$(grep -rniIF -- "$term" "$DIR" 2>/dev/null)"
  done < "$DENY"
  echo "INFO|deny-list|checked $(grep -cvE '^[[:space:]]*(#|$)' "$DENY") terms"
else
  report FAIL "deny-list missing" "create it (one private term per line; an empty file is allowed), or pass -d"
fi

# Words that suggest private material.
report WARN "sensitive word" "$(scan -i '\b(internal|confidential|proprietary|NDA|stealth|do not share|not for distribution)\b')"

# Quotations of 15 or more words, straight or curly quotes, in Markdown prose
# (script strings are not quotations).
long_quotes=$( { grep -rnIoE --include='*.md' '"[^"]{28,}"' "$DIR"; grep -rnIoE --include='*.md' '“[^”]{28,}”' "$DIR"; } 2>/dev/null \
  | awk '{ q = $0; sub(/^[^:]*:[0-9]+:/, "", q); n = split(q, w, /[[:space:]]+/); if (n >= 15) print }')
report FAIL "quotation of 15+ words" "$long_quotes"

# Runs of 15 words copied from a transcript (checks before transcripts are deleted).
if [ -n "$TRANSCRIPTS" ]; then
  if [ -d "$TRANSCRIPTS" ] && ls "$TRANSCRIPTS"/*.txt >/dev/null 2>&1; then
    tx_files=("$TRANSCRIPTS"/*.txt)
    skill_files=()
    while IFS= read -r f; do skill_files+=("$f"); done < <(grep -rlI . "$DIR" 2>/dev/null)
    copied=$(awk -v K=15 -v NT="${#tx_files[@]}" '
      function norm(s) { s = tolower(s); gsub(/\[[0-9]+\]/, " ", s); gsub(/[^a-z0-9 ]/, " ", s); return s }
      FNR == 1 { file_no++ }
      file_no <= NT {
        n = split(norm($0), w, /[[:space:]]+/)
        for (i = 1; i <= n; i++) if (w[i] != "") stream[++m] = w[i]
        next
      }
      !built {
        for (i = 1; i + K - 1 <= m; i++) {
          k = stream[i]; for (j = 1; j < K; j++) k = k " " stream[i + j]; seen[k] = 1
        }
        built = 1
      }
      {
        n = split(norm($0), w, /[[:space:]]+/); c = 0
        for (i = 1; i <= n; i++) if (w[i] != "") x[++c] = w[i]
        for (i = 1; i + K - 1 <= c; i++) {
          k = x[i]; for (j = 1; j < K; j++) k = k " " x[i + j]
          if (k in seen) { print FILENAME ":" FNR ":" $0; break }
        }
      }
    ' "${tx_files[@]}" ${skill_files[@]+"${skill_files[@]}"} 2>/dev/null)
    report FAIL "15+ words copied from a transcript" "$copied"
    echo "INFO|copy check|compared with ${#tx_files[@]} transcripts"
  else
    report FAIL "no transcripts to compare" "$TRANSCRIPTS"
  fi
fi

echo "SUMMARY|$FAILS fail, $WARNS warn"
if [ "$FAILS" -gt 0 ]; then
  echo "SUMMARY|blocked: remove every FAIL before publishing"
  exit 1
fi
exit 0
