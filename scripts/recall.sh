#!/usr/bin/env bash
# recall.sh <keyword>
#
# Print the full text of every shared-memory fact matching a keyword (case-
# insensitive, across title/tags/body). The index (MEMORY.md) is already in
# the Claude session's context via CLAUDE.md's @import; use this to pull the
# full detail of a specific learning on demand.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$DIR/lib.sh"

q="${1:-}"
[ -n "$q" ] || { echo "usage: recall.sh <keyword>" >&2; exit 2; }

ensure_dir
shopt -s nullglob
hits=0
for f in "$MEM_DIR"/*.md; do
  case "$(basename "$f")" in MEMORY.md|README.md) continue ;; esac
  if grep -qi -- "$q" "$f"; then
    hits=$((hits + 1))
    echo "=== $(basename "$f") ==="
    cat "$f"
    echo
  fi
done
[ "$hits" -gt 0 ] || echo "no memories match: $q"
