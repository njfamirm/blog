---
title: 'boss: A Long-Running Agent That Writes the Prompts for Me'
summary: 'Instead of re-explaining the same context in every new chat, I keep one long-running chat called boss. It turns rough requests into briefs, delegates the work, and checks what comes back — and I''m still learning where it breaks.'
date: 2026-12-29
tags:
  - AI
  - Agents
  - Workflow
---

Markdown context files are great, but a live chat context is more alive and closer at hand. Neither replaces the other. That's the thing that pushed me toward long-running agents.

In practice, I don't start each task from a blank prompt anymore. I tell one chat — I call it **boss** — what I'm trying to do, often in one messy sentence. It already holds the project context, the rules, the way I like things done, and what we tried last time. It turns my rough request into a more precise brief and hands that to a sub-agent or another chat. When the work comes back, boss checks it, follows up, and decides what to do next.

A small example from this week: I wanted Zed moved to Bun and all the leftover Node tooling removed. I didn't want to write a migration plan or remember which workflow files were involved. I handed the intent to boss; it briefed a worker, the worker made the changes and opened a PR, and boss watched the CI. When the Docker publish failed on a corepack symlink, the follow-up went through the same loop. I mostly looked at the result and decided whether it was what I wanted.

That's the part that has worked for me: context accumulates instead of resetting. A fresh chat is very smart, but it doesn't know our history. A long-running chat is less impressive on day one and more useful on day thirty.

## Where it breaks

I don't want to make this sound cleaner than it is. Long-running chats have their own failure modes.

They get heavy. The conversation collects stale assumptions and old file names. Sometimes boss is confidently wrong about the current state of a repository because it's remembering a version from three days ago. A context file can go stale too, but at least you can edit it directly. I'm still figuring out a good rhythm for compacting, summarizing, and resetting without losing the useful part of the context.

They can also be too eager. I've had moments where a worker went one step further than I intended — merging something I only wanted as a PR, or starting the next task before I had looked at the last one. The fix isn't "make the agent smarter"; it's clearer stop rules. Now I try to say explicitly what must not happen: don't merge without approval, stop after the PR, report before continuing. That is still a work in progress.

And more memory is not the same as more intelligence. I wrote a line in my notes after a product event that keeps coming back to me: the memory has to be curated, not just accumulated. A chat with a giant history can be worse than a short one with good notes. I'm learning to treat boss's context as something to maintain, not just something to grow.

## What I'm testing next

I want boss to be better at handing off work without losing the reasons behind a decision. Right now the live chat holds a lot of "why", while Markdown files hold the stable facts. Maybe the answer is a small summary before each delegation, or a shared decision log, or just shorter-lived chats with better handoff notes. I don't know yet.

For now, the pattern is simple: keep the context alive, let one agent write the briefs, and check the result. It's still evolving, and I'll write more when I understand the failure modes better.
