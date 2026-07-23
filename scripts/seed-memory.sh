#!/usr/bin/env bash
# seed-memory.sh
#
# One-time bootstrap: if the shared memory is empty, copy the example fact files
# shipped in this repo into /shared/memory and build the index. Idempotent —
# does nothing once the store already holds facts. Run this once on the first
# workspace so CLAUDE.md's @import of MEMORY.md resolves and the demo has a
# baseline.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$DIR/lib.sh"

EXAMPLES="$DIR/../memory-examples"

ensure_dir

seed() {
  shopt -s nullglob
  # Only real fact files count as "already seeded" — ignore a lone MEMORY.md.
  local facts=0 copied=0 f
  for f in "$MEM_DIR"/*.md; do
    case "$(basename "$f")" in MEMORY.md) continue ;; esac
    facts=$((facts + 1))
  done
  if [ "$facts" -gt 0 ]; then
    echo "memory already has $facts fact(s); nothing to seed"
    build_index
    return 0
  fi
  for f in "$EXAMPLES"/*.md; do
    cp "$f" "$MEM_DIR/$(basename "$f")"
    copied=$((copied + 1))
  done
  build_index
  echo "seeded $copied example fact(s) into $MEM_DIR"
}

with_lock "$MEM_DIR/.lock" seed
