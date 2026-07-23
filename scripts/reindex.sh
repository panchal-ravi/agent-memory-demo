#!/usr/bin/env bash
# reindex.sh
#
# Rebuild MEMORY.md from the fact files' frontmatter. The index is derived, not
# authoritative — the fact files are the source of truth — so this is safe to
# run any time to self-heal a stale or missing index.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$DIR/lib.sh"

ensure_dir
with_lock "$MEM_DIR/.lock" build_index
echo "reindexed: $MEM_DIR/MEMORY.md"
