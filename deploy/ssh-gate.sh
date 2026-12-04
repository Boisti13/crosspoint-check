#!/bin/sh
# Gate for a remote library: the forced command of crosspoint-check's SSH key
# on the machine that holds the Calibre library. It lets that key do exactly
# three things (list, get ID, put ID SIZE MTIME SHA256) and, if AFTER_REPAIR
# is set below, run that one command (`after-repair`). Nothing else.
# See docs/remote-library.md. Adjust AFTER_REPAIR and the last line to where
# the agent and the library are (the example reaches into a Proxmox container).
set -eu
set -f
# Command run for `after-repair`, fixed here so the key can't choose it.
# Example for Calibre-Web-Automated in Docker (refreshes its KOSync checksums):
# AFTER_REPAIR="docker exec calibre-web-automated python3 /app/calibre-web-automated/scripts/generate_book_checksums.py --force"
AFTER_REPAIR=""
# shellcheck disable=SC2086
set -- ${SSH_ORIGINAL_COMMAND:-}
if [ "${1:-}" = after-repair ] && [ $# -eq 1 ]; then
  [ -n "$AFTER_REPAIR" ] || { echo "crosspoint-check gate: no after-repair command set" >&2; exit 2; }
  # shellcheck disable=SC2086
  exec $AFTER_REPAIR >&2
fi
case "${1:-}" in
  list) [ $# -eq 1 ] || exit 2 ;;
  get)  [ $# -eq 2 ] || exit 2 ;;
  put)  [ $# -eq 5 ] || exit 2 ;;
  *) echo "crosspoint-check gate: not allowed" >&2; exit 2 ;;
esac
for arg in "$@"; do
  case "$arg" in *[!a-z0-9]*) echo "crosspoint-check gate: not allowed" >&2; exit 2 ;; esac
done
exec python3 /usr/local/lib/crosspoint-check/agent.py --library /calibre-library "$@"
