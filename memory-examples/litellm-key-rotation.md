---
name: litellm-key-rotation
title: LiteLLM virtual key rotates — never hardcode it
description: Read the key at call time via the apiKeyHelper; a copied key breaks on the next rotation.
tags: [llm, gateway, gotcha]
created_by: alice@ws-alice-api
created_at: 2026-07-20T09:12:00Z
updated_at: 2026-07-20T09:12:00Z
---

The per-project LiteLLM virtual key is served by `/usr/local/bin/llm-key` (wired
as Claude Code's `apiKeyHelper`) and is re-minted server-side. If you copy the
key value into a script, a `.env`, or a Makefile, it stops working after the
next rotation and you get 401s from the gateway.

Always let the helper supply it at call time. Never persist the literal value.
