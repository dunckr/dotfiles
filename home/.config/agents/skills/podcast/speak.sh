#!/usr/bin/env bash
# Read a script aloud with Kyutai Pocket TTS.
#   speak.sh <text-file>   generate audio and play it in the background
#   speak.sh stop          stop whatever is playing
set -euo pipefail

dir="${TMPDIR:-/tmp}/podcast"
mkdir -p "$dir"
pidfile="$dir/afplay.pid"

stop() {
  if [[ -f "$pidfile" ]]; then
    kill "$(cat "$pidfile")" 2>/dev/null || true
    rm -f "$pidfile"
  fi
}

case "${1:-}" in
  stop) stop; exit 0 ;;
  "") echo "usage: speak.sh <text-file> | stop" >&2; exit 1 ;;
esac

text="$(cat "$1")"
out="$dir/podcast-$(date +%s).wav"

uvx pocket-tts generate -q --text "$text" --output-path "$out" >/dev/null 2>&1

stop
nohup afplay "$out" >/dev/null 2>&1 &
echo $! >"$pidfile"
echo "$out"
