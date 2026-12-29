---
title: 'boss: A Long-Running Agent That Writes the Prompts for Me'
summary: 'Instead of starting from zero every time, I hand context engineering and prompting to a long-running agent called boss, which delegates the rest to sub-agents and other chats.'
date: 2026-12-29
tags:
  - AI
  - Agents
  - Workflow
---

Most of my day now runs through AI — for work, for learning, for automation, for all sorts of things.

But the thing that has worked best for me is long-running agents: handing context engineering and prompt writing over to the agent itself. It understands how I work, understands the need better, and ends up writing more precise prompts. It's much better than starting from zero every single time and explaining again who we are, what the project is, what the rules are, and so on.

Markdown context files are great, but a live chat context is more alive and closer at hand. Neither replaces the other. That's why my coding and AI workflow became "work with one agent" that delegates the rest to sub-agents or other chats, and handles the prompting and communication with them itself.

I call this model **boss**. It's one chat that doesn't spend much time in the code itself. Instead it holds the context, splits the work, gives precise briefs, checks the answers, and follows up when something doesn't add up. For me this has been more productive than starting a fresh chat with a fresh prompt every time: knowledge and style accumulate in the same living chat over time, and at any moment it can hand parallel work off to someone else.

This is still evolving, and I'll write more about it later.
