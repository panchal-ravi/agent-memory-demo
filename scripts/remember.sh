#!/usr/bin/env bash
# remember.sh "<title>" [tags...]   (fact body on stdin)
#
# Save a reusable learning to the project's shared memory so every other
# workspace's Claude session inherits it. Writes one frontmatter'd markdown
# file and regenerates the index — all under an exclusive lock so concurrent
# sessions in different workspaces can't clobber each other.
#
# Example:
#   ./scripts/remember.sh "CI needs more heap" build ci <<'EOF'
#   The web build OOMs on the default node heap. Set
#   NODE_OPTIONS=--max-old-space-size=4096 before `npm run build`.
#   EOF
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$DIR/lib.sh"

title="${1:-}"
[ -n "$title" ] || { echo "usage: remember.sh \"<title>\" [tags...]   (fact body on stdin)" >&2; exit 2; }
shift
tags="$*"

slug="$(slugify "$title")"
[ -n "$slug" ] || { echo "error: title produced an empty slug" >&2; exit 2; }

body="$(cat)"
[ -n "$(printf '%s' "$body" | tr -d '[:space:]')" ] || { echo "error: no fact body on stdin" >&2; exit 2; }

author="${MEMORY_AUTHOR:-${USER:-unknown}@${WORKSPACE_NAME:-$(hostname -s 2>/dev/null || echo workspace)}}"
now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
desc="$(printf '%s\n' "$body" | awk 'NF{print; exit}' | cut -c1-100)"

ensure_dir

write_fact() {
  local f="$MEM_DIR/$slug.md"
  # Preserve original created_at on update (don't duplicate — refine in place).
  local created="$now"
  if [ -f "$f" ]; then
    local prev; prev="$(fm "$f" created_at)"
    [ -n "$prev" ] && created="$prev"
  fi
  {
    echo "---"
    echo "name: $slug"
    echo "title: $title"
    echo "description: $desc"
    echo "tags: [${tags// /, }]"
    echo "created_by: $author"
    echo "created_at: $created"
    echo "updated_at: $now"
    echo "---"
    echo
    printf '%s\n' "$body"
  } > "$f"
  build_index
}

with_lock "$MEM_DIR/.lock" write_fact
echo "remembered: $slug  ->  $MEM_DIR/$slug.md"
