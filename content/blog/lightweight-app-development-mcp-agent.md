---
title: 'Lighter App Development with MCP and an Agent'
summary: 'Instead of building a new UI for every small need, I''ve been exposing small services as MCP tools and calling them from an agent in Telegram or the terminal. It is fast — and I''m learning where chat is still the wrong interface.'
date: 2026-12-29
tags:
  - AI
  - MCP
  - Agents
  - Automation
---

The blog you're reading has an MCP endpoint. It has tools like `list_posts`, `get_post`, `search_posts`, `create_post`, and `update_post`. The notes service I've been building, Vault Hub, has another set: `search`, `read_note`, `edit_file`, `note_links`, and so on. None of those needed a new frontend. They needed a small service and a door for the agent to knock on.

That has become a pattern for me: keep the service small, expose its capabilities through MCP, and put the agent where I already am — usually Telegram or a terminal. For a lot of small needs, I never open a new admin panel, and I never write a custom form. I ask for what I want.

I don't mean this as a universal rule. I still need real UIs. A chat window is a terrible place to browse a table, edit structured data, or do a multi-step visual workflow. I've hit that wall often enough to know when a proper screen is worth building. But for quick lookups, small edits, and one-off automations, the MCP route has been much lighter.

## What actually got lighter

The first version of my Obsidian setup had a lot of moving parts: files, a sync layer, a Git remote, and a separate MCP service written in Node. The new one is a single Rust binary that serves the vault and speaks MCP. The agent can search, read a note, make a careful edit with an `expected_hash`, and fail loudly on a conflict instead of overwriting something. I didn't build a UI for any of that. I just gave the service a clean set of tools.

The blog works the same way. The content lives in D1, the admin panel exists for the things a UI is better at, and the MCP endpoint lets an agent read or update a post when I'm already in a chat. One service, two kinds of access.

Maybe the biggest change is psychological: when a capability is behind an MCP tool, I'm much more likely to use it in the middle of another task. Writing a new frontend for a five-minute need is friction. Calling a tool from a chat is almost free.

## Where chat is still the wrong UI

I don't want to oversell this. I've noticed a few things that MCP and chat are bad at:

- **Browsing and comparing.** If I want to scan a list, sort it, and click around, a chat reply is clumsy. The board and the blog admin panel exist for a reason.
- **Structured editing.** Forms with validation and previews are still useful. A message like "update three fields on this record" is fine until it isn't, and then a screen is better.
- **Destructive actions.** Any operation that deletes or overwrites something needs clear rules and confirmation. I've been learning to make tools refuse ambiguous writes rather than trusting the model to be careful.
- **Cost and context.** A longer conversation isn't automatically better. My notes from a product event had a line I keep thinking about: more memory is not equal to more intelligence — the memory needs to be curated. The same is true for agent context. Caching and context size are real parts of the UX, not implementation details.

## The agent core I'm still trying to define

I wrote in my Obsidian notes, very briefly, that I wanted a lightweight app-development setup with MCP and an agent. When I look at that note now, it is mostly a few half-lines, not a finished architecture:

- "can add MCP via plugin"
- "for better admin panel, customize..."
- "MCP should be brought up"
- and a line from a talk: "Agent Boss is an important term."

That's closer to how this actually develops for me: a small note, a prototype, and then slowly noticing which part is useful. The combination I keep coming back to is: small services, clear tools, an agent that is always close at hand, and a real UI only where it earns its place.

There is still plenty I haven't figured out — permissions, cost, how much context the agent should carry, and when a chat should hand off to a proper screen. But the path so far has been useful, and I'd rather share it while it's still a bit messy than wait until it sounds finished.
