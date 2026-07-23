# Shared-Volume Cross-Workspace Agent Memory (showcase)

A **configuration-only** showcase of the platform's shared-volume capability: AI
coding agents (Claude Code) running in different workspaces of the same project
**share their learnings** through a shared volume, and every new session gets that
accumulated knowledge **injected into its context** automatically.

**Zero platform code.** This is a repo (`CLAUDE.md` + shell scripts) plus one
admin-created shared volume. It demonstrates what a project team can build on top
of the shared-volume primitive — nothing is baked into the Portal.

## How it works — three existing platform seams, chained

1. **Shared volume** — a project-admin creates a **read-write** volume named
   `memory` in the Portal (Shared Volumes page). The platform auto-mounts it at
   `/shared/memory` in every workspace of the project, and auto-selects it on
   workspace create. This is the durable, cross-workspace store.
2. **Repo auto-clone** — every workspace clones this repo to `/home/dev/project`.
   Claude Code reads the repo-root `CLAUDE.md` into context on every session.
3. **`@import`** — `CLAUDE.md` contains `@/shared/memory/MEMORY.md`, so the live
   index of accumulated learnings is pulled into context from the first message —
   no tool call needed. Imports are re-expanded fresh at every session launch, so a
   new session always sees the latest team knowledge. That is the "injected into
   context" part, done by config.

   **Trust gate:** because `/shared` is outside the workspace's working directory
   (`/home/dev/project`) — and the platform requires shared volumes to mount under
   `/shared` — Claude Code shows a **one-time approval** the first time it loads this
   external import. For a *secured* dev workspace that prompt is the point: agent
   context isn't loaded from outside the repo without an explicit trust decision.
   `CLAUDE.md` also carries an explicit "read `/shared/memory/MEMORY.md` first"
   directive, so the knowledge still lands even if the pre-load import is declined.

The store mirrors the one-fact-per-file + regenerated-index model: each learning is
a markdown file with frontmatter under `/shared/memory/`, and `MEMORY.md` is a
derived index. The agents curate it themselves, guided by the protocol in
`CLAUDE.md` (check before duplicating, one fact per file, prune what's wrong).

```
/shared/memory/                 (the RW shared volume)
├── MEMORY.md                   index — regenerated, @import'd into every session
├── litellm-key-rotation.md     one learning per file (frontmatter + body)
├── shared-cache-envs.md
└── ...
```

## Scripts

All are pure shell run inside a workspace against the mounted `/shared/memory`.
They use `flock` on the workspace (EFS) and fall back to an atomic `mkdir` lock
where `flock` is unavailable, so concurrent workspaces never corrupt the index.

| Script | Purpose |
| --- | --- |
| `scripts/remember.sh "<title>" [tags...]` | Save/refine a learning (body on stdin). Atomic. |
| `scripts/recall.sh <keyword>` | Print full text of matching learnings. |
| `scripts/reindex.sh` | Rebuild `MEMORY.md` from the fact files (self-heal). |
| `scripts/seed-memory.sh` | One-time: copy `memory-examples/` in if the store is empty. |

Override the store location for local testing: `MEMORY_DIR=/tmp/mem ./scripts/reindex.sh`.

## Setup (project-admin, one time)

1. **Enable the flag** at platform apply time: `enable_shared_volume=true`
   (`PORTAL_SHARED_VOLUME_ENABLED`). Already merged; just turned on.
2. In the Portal → your project → **Shared Volumes** → create a volume:
   - Name: `memory`
   - Mount path: `/shared/memory`
   - Access: **read-write**
3. Configure (or add) a **Claude Code** workspace flavor whose repo points at this
   repo, so cloned workspaces get this `CLAUDE.md` + scripts.

## Demo: knowledge crosses workspaces

1. **Workspace A** (developer *alice*): launch it (keep the `memory` volume checked).
   Run once: `./scripts/seed-memory.sh`. Then, in a Claude session, hit and solve a
   gotcha and save it:
   ```bash
   ./scripts/remember.sh "Portal login must be a normal browser window" auth sso <<'EOF'
   Boundary SSO reuse fails from an incognito window because the shared IdP session
   isn't visible. Do the Portal OIDC login in a normal window, then Connect.
   EOF
   ```
2. **Workspace B** (developer *pravi*): launch a **fresh** workspace. Open a Claude
   session (approve the one-time shared-memory trust prompt if shown) and ask about
   SSO/login. Because `CLAUDE.md` `@import`s `/shared/memory/MEMORY.md`, alice's
   learning is already in pravi's context — the agent applies it instead of
   rediscovering it. This is the payoff: knowledge crossed workspaces with no code.
3. **Isolation:** a workspace in a *different* project has no `memory` volume and
   sees none of this — the store is name-scoped per project.

## Verify locally (no platform)

```bash
export MEMORY_DIR="$(mktemp -d)"
./scripts/seed-memory.sh
echo "a learning body" | ./scripts/remember.sh "Test learning" demo
./scripts/recall.sh learning
cat "$MEMORY_DIR/MEMORY.md"
```
