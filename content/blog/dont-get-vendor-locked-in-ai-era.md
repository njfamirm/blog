---
title: 'Keeping My Stack Swappable: Where I Draw the Line on Vendor Lock-In'
summary: 'After three years on a custom stack I had to migrate away from, I''ve become careful about lock-in. In the AI era I try to keep my data, context, and agent workflow portable — while accepting that some lock-in is a conscious trade-off.'
date: 2026-12-29
tags:
  - AI
  - Engineering
  - Architecture
  - Vendor Lock-in
---

I'm careful about vendor lock-in, and I know exactly where that instinct comes from. I spent about three years on a custom stack before moving away from it. We had our own database, our own state layer, our own way of doing everything. I wrote an audit of that experience in my [Not-Invented-Here post](/en/blog/not-invented-here-audit), but the short version is: it worked, it was fast, and it also made me quietly stressed about data safety, made the client heavier than it needed to be, and made hiring painfully difficult. Every migration we did after that removed code.

I'm not saying tools or platforms are bad. Use them, enjoy them, let them make you faster. I'm just saying I now try to keep half an eye on the exit door. In the AI era I think that matters even more than before.

## What I try to keep portable

I don't need every layer to be swappable. But a few things should not be trapped:

- **My data.** Notes stay as plain Markdown. Sync metadata lives in SQLite. Nothing important should exist only in a vendor's database.
- **My context.** Project rules, decisions, and learnings stay in files and notes I can read without a particular model provider. A chat history is useful, but it shouldn't be the only place where my reasoning lives.
- **My tools.** MCP has been a nice boundary here. If a capability is exposed through a standard tool interface, changing the model or client on the other side doesn't require rewriting the service.
- **My workflow.** I want to be able to move to a different model, switch providers, or run something locally without starting from zero.

The goal isn't to build a giant abstraction layer over every SDK. It's to keep the center of my work — data, context, tools — portable enough that changing the edges isn't a crisis.

## Portability isn't free

This is the part I'm still figuring out. A generic wrapper can hide features that make a specific provider good. Lowest-common-denominator abstractions slow you down. Sometimes using a hosted service directly is simply the right call.

So I've been trying to be more honest about where I accept lock-in and where I don't:

- **I accept lock-in on some interfaces.** Telegram is where I chat with my agents. I'm not building my own messenger to stay portable.
- **I accept it on some model features.** A specific model may be much better at a task. I'll use it and keep the rest of the system independent where I can.
- **I refuse it on my notes and context.** Plain files, standard protocols, and a way to run the core locally matter to me. That's the data I can't easily recreate.
- **I refuse it when migration would be a rewrite.** If changing a price or a policy turns into a months-long project, the lock-in is too deep.

Not out of fear of change. I like trying new tools. It's more that I've already lived through one migration where the cost was much higher than expected, and I'd rather not repeat that with a model provider or a platform I can't control.

## A small example

When I started building Vault Hub for my Obsidian vault, I deliberately kept the core as plain Rust files and SQLite, with MCP native in the service. A model or agent can connect to it, but the service doesn't depend on which model is on the other end. If I decide to change my agent setup tomorrow, my notes are still mine, in Markdown, with a clear API.

Maybe that sounds obvious. Honestly, a few years ago I would have complained about the extra work of keeping boundaries. Now it feels like the minimum I want for anything that holds my data or my daily workflow. I'm still learning where exactly to draw the line; sometimes a little convenience is worth a little lock-in. I just want that to be a choice I make consciously.
