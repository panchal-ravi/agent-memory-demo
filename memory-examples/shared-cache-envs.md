---
name: shared-cache-envs
title: Build caches are auto-wired at /shared/cache — don't override them
description: GOMODCACHE/GOCACHE/npm/pip already point at the shared volume; re-exporting them defeats the warm cache.
tags: [build, cache, convention]
created_by: pravi@ws-pravi-api
created_at: 2026-07-21T14:03:00Z
updated_at: 2026-07-21T14:03:00Z
---

When the project has a `cache` shared volume, the workspace entrypoint exports
`GOMODCACHE`, `GOCACHE`, `npm_config_cache`, and `PIP_CACHE_DIR` under
`/shared/cache/*` via `/etc/profile.d/shared-cache.sh`. That's what makes a
fresh workspace's first `go build` / `npm install` fast — the cache is already
warm from other workspaces.

Re-exporting those variables to local paths (or `~/.cache`) silently defeats it.
Leave them alone.
