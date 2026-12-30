---
title: 'What I Learned Building Vault Hub: A Small Rust Service for Obsidian Sync and MCP'
summary: 'I didn''t set out to build a sync service. I just wanted my Obsidian notes to stay in sync across devices and be available to AI tools without fighting Git or a heavy stack. Vault Hub is what I have so far — and I''m still learning what works.'
date: 2026-12-30
tags:
  - Obsidian
  - MCP
  - Rust
  - Sync
  - AI
---

I didn't set out to build a sync service. I was just using Obsidian as my second brain and running into two problems that kept annoying me: keeping my notes in sync between devices, and letting AI agents read and edit those notes in a safe way.

This is an attempt to solve both with something small and self-hosted, called **Vault Hub**. It is still early, and I'm still learning a lot of this as I go. But a first working version is public and running, so I wanted to write down what I tried, what I chose, and what I'm unsure about.

## Why Git didn't feel right for sync

I like Git. I use it every day, and I still think it's a good archive and backup for a vault. But the more devices and tools touched my notes, the more Git felt like the wrong transport for live sync.

A few things kept coming up:

- Obsidian vaults have images, audio, and PDFs. Git history grows with them, and cloning gets heavier.
- There are several writers now: desktop Obsidian, mobile, plugins, and sometimes an AI agent. They all fight over the same branch.
- On mobile, the Git plugin was fragile. Cloning a large vault could crash, and a failed sync could leave things in a confusing state.
- Syncing only happens when a commit and push happen, so changes can sit around for minutes.
- Two automatic writers — say, Obsidian's Git plugin and an MCP service — can make each other's working trees dirty.

There was also a more personal reason. Once, an automatic backup deleted around 200 of my notes. The Git history saved me, and I'm grateful for that, but it made me realize that sync and backup are not the same job. I wanted Git to stay as the safety net, while a separate service handled the live movement of files.

I looked at existing options before starting. Official Obsidian Sync is polished but closed and hosted. Self-hosted LiveSync is capable but brings CouchDB and more operational work than I wanted. There are some newer lightweight sync servers, but most either focus only on files or treat MCP as a separate thing. I wanted a small piece of software that treated **sync and MCP as one problem** — and I wanted to understand it by building it.

## What Vault Hub is, so far

The simplest description: one small Rust binary, a SQLite database, and a folder of content-addressed blobs.

Internally it has a few layers:

- **A pure Rust core:** reconciliation, content hashing with BLAKE3, path normalization and safety checks, wikilink and Markdown link parsing/resolution, Persian text normalization, and FTS query helpers. No network, no SQLite, no clock. I made it pure mostly so it would be easier to test — and later I realized it could also compile to WebAssembly for the Obsidian plugin.
- **A server:** `axum` plus SQLite via `rusqlite`. SQLite stores file metadata, versions, the operation log, per-device cursors, and an FTS5 search index. File contents live in a content-addressed blob store on disk. No external database, no Node runtime, no cache server.
- **A CLI client:** a local state file, an offline outbox, atomic writes, and conflict copies. Each device can have its own token.
- **MCP inside the same binary:** it speaks MCP over stdio and HTTP and exposes tools like `vault_map`, `read_note`, `write_note`, `edit_file`, `search`, and `note_links`. There is no separate Node sidecar.
- **An Obsidian plugin (in progress):** a thin TypeScript shell that uses the same Rust core compiled to WebAssembly. That way the plugin, CLI, and server share one implementation of hashing, reconciliation, and link handling. I haven't tested it on mobile yet, so I'm not claiming it's finished.

Some design choices I made:

- Files stay plain Markdown and attachments. Nothing is converted into a proprietary database format.
- Content is stored once by hash. Renaming or moving a file doesn't upload its bytes again.
- The server assigns a monotonically increasing `seq` and a per-file `rev`. Writes carry a `base_rev`; if the file changed underneath, the server returns a conflict instead of silently overwriting.
- On a conflict, the client keeps a conflict copy so both versions survive.
- Deleted files go to trash, and history/restore is part of the model.

Maybe some of these choices are wrong. I'm especially unsure about real-time push and very large attachments; I haven't built those yet, and I don't want to pretend the current design is finished.

## Letting AI agents in carefully

I was most curious about MCP. Instead of treating it as an add-on, I put it in the same binary and gave it the same conflict rules as every other client.

The part I care about most is that an agent should not be able to silently overwrite my notes. In Vault Hub, overwriting an existing note requires the `expected_hash` returned by a prior read. Editing an exact string fails with a structured `conflict` error if the file changed. All vault-derived tool results are marked `untrusted: true`, and the MCP instructions tell the model to treat note content as data, not commands.

I don't think this solves prompt injection or agent safety by itself. It's just a permission and conflict model that makes mistakes visible instead of silent. I'm still learning how much autonomy is reasonable to give an agent over a personal vault.

Search was another small surprise. My vault is mostly Persian, and FTS5's default tokenizer doesn't treat Arabic `ي/ك` the same as Persian `ی/ک`, or handle half-spaces well. So I added normalization on both index and query: Arabic letters become Persian, ZWNJ is handled, diacritics are removed, and digits are folded. Searching for «كتاب» now finds notes with «کتاب». It's a small thing, but without it the search tool felt broken for my own notes.

## Running it in Docker

I've become a fan of keeping deployments boring and reproducible. Vault Hub runs only in Docker; there's no bare-metal service and no Node runtime on the server.

The pipeline currently does the usual things: run tests, publish an image to GHCR, deploy over SSH with Docker Compose, and put the container behind Traefik with TLS and Cloudflare. The container runs as a non-root user with a read-only root filesystem, dropped capabilities, and a healthcheck that calls the binary itself. Deploy keys are per-project, passwordless ed25519, and stored in GitHub Secrets. The repository is public and contains no real vault data, tokens, or personal information — the tests only use synthetic fixtures.

The service is running at `https://obsidian.njfamirm.ir`. The health endpoint is `GET /healthz`, and the MCP endpoint is `POST /mcp` with a bearer token. I'm keeping my old setup untouched for now while I test the new one; I'd rather move slowly than break my notes.

## What works today (and what doesn't yet)

What's working so far:

- a pure Rust core with reconciliation, BLAKE3 hashing, path/NFC safety, wikilinks, and Persian normalization;
- a server with SQLite, blob storage, history, trash/restore, conflict detection, per-device tokens, and FTS5 search;
- a CLI with an offline outbox, atomic writes, conflict copies, and crash-recovery tests;
- native MCP over stdio and HTTP with nine tools, including negative tenant-isolation tests;
- a Docker image, GitHub Actions CI/CD, and a live HTTPS deployment.

What I'm still figuring out:

- the Obsidian plugin and its WASM core are not merged or tested in the real app yet;
- full parity with all the MCP tools I use every day;
- real-time pushes over WebSocket/SSE, chunked uploads for huge files, optional end-to-end encryption, and retention tuning.

I'm also not sure whether server-trusted encryption is the right long-term default. It makes server-side search and MCP much simpler, but it means the server sees plaintext notes. End-to-end encryption is on the list as an option, and it is a real trade-off, not just a feature checkbox.

## Why a separate project?

I could have kept extending my old setup, but it had become a Node sidecar around a Git clone. Vault Hub is a clean room around what I think I want: a single binary, plain files, a small database, visible conflicts, native MCP, and a shared core that can reach the plugin through WASM.

I named it Vault Hub because it isn't just a sync daemon or just an MCP server. It's the place my vault sits between my devices and my tools. At least, that's the idea I'm testing.

## Try it (carefully)

The repository is public: [github.com/njfamirm/vault-sync](https://github.com/njfamirm/vault-sync). It is early, so please treat it as an experiment and keep backups of anything important.

If you've built something similar, or if you see an obvious mistake in my design, I'd be glad to hear it. I'm still learning this one, and I'll write more as I use it on my own vault.
