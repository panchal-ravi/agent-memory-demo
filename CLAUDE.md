# Project Shared Memory — how this team's Claude sessions share what they learn

This project mounts a **shared volume** at `/shared/memory` that is the same for
every workspace in the project. It is this team's collective long-term memory:
learnings that one developer's Claude session discovers are saved there, and are
then available to every other session — in existing workspaces and brand-new ones.

## First, every session: load the shared knowledge

Before doing anything else, **read the team's shared knowledge index at
`/shared/memory/MEMORY.md`**. It lists everything this project's sessions have already
learned — consult it before solving anything, because the answer may already be there.
To pull the full detail of any entry, run `./scripts/recall.sh <keyword>` or read the
fact file it links to.

The line below *pre-loads* that same index into your context automatically at launch,
so it's present from the first message:

@/shared/memory/MEMORY.md

> **Trust gate (expected):** because `/shared` is outside this repo, Claude Code asks
> for a one-time approval the first time it loads the import above — this is the
> secured workspace's governance surfacing, not an error. Approve it to keep the index
> pre-loaded. If it's declined or the file doesn't exist yet, the "read
> `/shared/memory/MEMORY.md` first" step above still delivers the same knowledge — and
> if the file is missing entirely, run `./scripts/seed-memory.sh` once.

## When to save a learning

Save to shared memory when you discover something **reusable and non-obvious** that
would save a teammate time or stop them repeating a mistake:

- a gotcha or footgun (a rotating credential, an env var that must/mustn't be set)
- a fix for a confusing error, with the root cause
- a project convention that isn't written down elsewhere
- a piece of hard-won context about how the platform behaves

Do **not** save: anything already in the repo/docs, one-off facts specific to a
single task, secrets, or anything you're only guessing at.

## How to save (use the helper — it's atomic across workspaces)

```bash
./scripts/remember.sh "<short title>" [tags...] <<'EOF'
<the fact — a few sentences. Lead with the actionable point, then the why.>
EOF
```

`remember.sh` writes one file per fact and regenerates the index under a lock, so
two workspaces saving at once won't corrupt anything.

**Curate, don't accumulate:**
- Check the index above first. If a fact already covers it, refine that entry by
  calling `remember.sh` with the **same title** (it updates in place — no duplicate).
- Keep one fact per file. Keep it short.
- If you find an entry that's now wrong, correct it (same title) or delete the file
  and run `./scripts/reindex.sh`.

## How to recall

The index is always in your context. To pull the full text of a specific learning:

```bash
./scripts/recall.sh <keyword>
```

## Contract

This whole mechanism is **pure configuration** on top of the platform's shared-volume
capability — this repo (a `CLAUDE.md` + a few shell scripts) plus one admin-created
shared volume. There is no change to the platform itself.
