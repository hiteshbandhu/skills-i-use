#!/usr/bin/env bash
# Fetch one caption track per YouTube video with yt-dlp, as timestamped text.
#
# Never downloads or plays media: yt-dlp runs with --skip-download and only the
# subtitle file is written. Sleeps between videos, backs off on HTTP 429, and
# stops cleanly when the retry budget runs out.
#
# Usage:
#   fetch-transcripts.sh -o OUT_DIR [-t TRANSCRIPT_DIR] [-l LANG] [-s SLEEP] [-r RETRIES] ID_OR_URL...
#
# Writes:
#   TRANSCRIPT_DIR/<id>.txt   "[seconds] text" per cue. Working material only:
#                             never commit or publish; delete after use. Defaults to
#                             ${TMPDIR:-/tmp}/learn-from-youtube/<basename of OUT_DIR>,
#                             outside any repository. Refuses a folder that Git tracks.
#   OUT_DIR/sources.tsv       id, upload_date, channel, duration, title, url
#   OUT_DIR/failures.log      one line per failed or skipped video
#
# Exit: 0 all succeeded, 2 some failed or skipped, 1 usage or setup error.

set -uo pipefail

usage() {
  sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
}

OUT=""
TDIR=""
SUB_LANG="en"
SLEEP=8
RETRIES=3

while getopts "o:t:l:s:r:h" opt; do
  case "$opt" in
    o) OUT="$OPTARG" ;;
    t) TDIR="$OPTARG" ;;
    l) SUB_LANG="$OPTARG" ;;
    s) SLEEP="$OPTARG" ;;
    r) RETRIES="$OPTARG" ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))

[ -n "$OUT" ] && [ $# -gt 0 ] || usage
for n in "$SLEEP" "$RETRIES"; do
  case "$n" in ""|*[!0-9]*) echo "error: -s and -r take whole numbers" >&2; exit 1 ;; esac
done
case "$SUB_LANG" in *[!A-Za-z-]*|"") echo "error: -l takes one language code, for example en" >&2; exit 1 ;; esac

if ! command -v yt-dlp >/dev/null 2>&1; then
  echo "error: yt-dlp not found. Install it (for example 'brew install yt-dlp' or 'pipx install yt-dlp')," >&2
  echo "       or use the browser fallback in sources.md." >&2
  exit 1
fi

TSV="$OUT/sources.tsv"
FAILS="$OUT/failures.log"
TMP_BASE="${TMPDIR:-/tmp}"
[ -n "$TDIR" ] || TDIR="${TMP_BASE%/}/learn-from-youtube/$(basename "$OUT")"
mkdir -p "$OUT" "$TDIR"

# Transcripts must never be committed: refuse a folder inside a Git work tree
# unless Git ignores it.
if git -C "$TDIR" rev-parse --is-inside-work-tree >/dev/null 2>&1 &&
   ! git -C "$TDIR" check-ignore -q "$TDIR"; then
  echo "error: $TDIR is inside a Git repository and not ignored." >&2
  echo "       Pass -t with a folder outside any repository (the default is under \${TMPDIR:-/tmp})." >&2
  exit 1
fi
echo "transcripts -> $TDIR"
[ -f "$TSV" ] || printf 'id\tupload_date\tchannel\tduration\ttitle\turl\n' > "$TSV"
touch "$FAILS"

TAB=$'\t'
META="%(id)s${TAB}%(upload_date)s${TAB}%(channel)s${TAB}%(duration_string)s${TAB}%(title)s${TAB}%(webpage_url)s"

# Extract an 11-character video ID from an ID or a common YouTube URL.
video_id() {
  local s="$1" id=""
  case "$s" in
    *v=*)          id="${s#*v=}" ;;
    *youtu.be/*)   id="${s#*youtu.be/}" ;;
    *shorts/*)     id="${s#*shorts/}" ;;
    *embed/*)      id="${s#*embed/}" ;;
    *live/*)       id="${s#*live/}" ;;
    *)             id="$s" ;;
  esac
  id="${id%%[&?#/]*}"
  if [[ "$id" =~ ^[A-Za-z0-9_-]{11}$ ]]; then echo "$id"; else return 1; fi
}

# Convert WebVTT to "[seconds] text", dropping tags and auto-caption repeats.
vtt_to_text() {
  awk '
    /-->/ {
      n = split($1, p, ":")
      s = (n == 3) ? p[1] * 3600 + p[2] * 60 + p[3] : p[1] * 60 + p[2]
      t = int(s); next
    }
    /^WEBVTT/ || /^Kind:/ || /^Language:/ || /^NOTE/ { next }
    {
      line = $0
      gsub(/<[^>]*>/, "", line)
      gsub(/&nbsp;/, " ", line); gsub(/&#39;/, "\047", line); gsub(/&quot;/, "\"", line)
      gsub(/&amp;/, "\\&", line)
      gsub(/&lt;/, "<", line); gsub(/&gt;/, ">", line)
      gsub(/^[ \t]+|[ \t]+$/, "", line)
      if (line == "" || line == last1 || line == last2) next
      print "[" t "] " line
      last2 = last1; last1 = line
    }
  ' "$1"
}

fail() { printf '%s\t%s\n' "$1" "$2" >> "$FAILS"; FAILED+=("$1 ($2)"); }

OK=()
FAILED=()
STOP=""
first=1

for arg in "$@"; do
  if ! id=$(video_id "$arg"); then
    fail "$arg" "not a YouTube video ID or URL"
    continue
  fi
  if [ -n "$STOP" ]; then
    fail "$id" "skipped: $STOP"
    continue
  fi
  if [ -s "$TDIR/$id.txt" ]; then
    echo "skip  $id (transcript already present)"
    grep -q "^$id$TAB" "$TSV" || echo "      note: no metadata row for $id in sources.tsv"
    OK+=("$id")
    continue
  fi

  [ "$first" -eq 1 ] || sleep "$SLEEP"
  first=0

  attempt=0
  wait=30
  langs="$SUB_LANG"
  while :; do
    echo "fetch $id (attempt $((attempt + 1)))"
    log=$(yt-dlp \
      --skip-download --no-playlist --ignore-no-formats-error \
      --write-subs --write-auto-subs --sub-langs "$langs" --sub-format vtt \
      --sleep-subtitles 3 --sleep-requests 1 \
      --retries 2 --extractor-retries 2 --no-progress \
      --print-to-file "$META" "$TSV" \
      -o "$TDIR/%(id)s.%(ext)s" \
      "https://www.youtube.com/watch?v=$id" 2>&1)
    rc=$?

    vtt=""
    for f in "$TDIR/$id.$SUB_LANG.vtt" "$TDIR/$id.$SUB_LANG"-*.vtt; do
      if [ -s "$f" ]; then vtt="$f"; break; fi
    done
    if [ -n "$vtt" ]; then
      vtt_to_text "$vtt" > "$TDIR/$id.txt"
      rm -f "$TDIR/$id".*.vtt
      echo "ok    $id ($(wc -l < "$TDIR/$id.txt" | tr -d ' ') lines)"
      OK+=("$id")
      break
    fi

    if echo "$log" | grep -qiE 'HTTP Error 429|Too Many Requests'; then
      attempt=$((attempt + 1))
      if [ "$attempt" -gt "$RETRIES" ]; then
        STOP="rate limited (HTTP 429) after $RETRIES retries; wait 15+ minutes or use the browser fallback"
        fail "$id" "$STOP"
        break
      fi
      echo "429   $id; waiting ${wait}s before retry"
      sleep "$wait"
      wait=$((wait * 2))
      continue
    fi

    if echo "$log" | grep -qiE "confirm you.re not a bot|Sign in to confirm"; then
      STOP="YouTube bot check; stop and use the browser fallback"
      fail "$id" "$STOP"
      break
    fi

    # No exact-language track: try one regional variant (for example en-US) once.
    if [ "$langs" = "$SUB_LANG" ] && [ "$rc" -eq 0 ]; then
      langs="^$SUB_LANG-[A-Za-z]+\$"
      sleep 3
      continue
    fi

    reason=$(echo "$log" | grep -E '^(ERROR|WARNING)' | tail -1 | cut -c1-200)
    if [ -z "$reason" ]; then
      reason="no '$SUB_LANG' captions (exit $rc)"
    fi
    fail "$id" "$reason"
    break
  done
done

# Retries can print the same metadata row twice.
awk '!seen[$0]++' "$TSV" > "$TSV.tmp" && mv "$TSV.tmp" "$TSV"

echo
echo "transcripts: ${#OK[@]} ok, ${#FAILED[@]} failed or skipped"
for f in ${FAILED[@]+"${FAILED[@]}"}; do echo "  FAILED  $f"; done
echo "Transcripts are working material: do not commit or publish them; delete after composing."

[ "${#FAILED[@]}" -eq 0 ] && exit 0
exit 2
