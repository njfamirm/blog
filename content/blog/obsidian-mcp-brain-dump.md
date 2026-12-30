---
title: 'Lowering the Friction to Write Notes'
summary: 'I spent years changing note-taking apps and redesigning folder structures before realizing the real problem was friction. Writing is how I think, and notes don''t need a perfect home before they get written down.'
date: 2026-12-29
tags:
  - Notes
  - Writing
  - Obsidian
  - AI
---

I have been taking notes for about six years. I started in Google Keep, then used a paper notebook, then Google Docs, then OneNote, and finally ended up in Obsidian. Each one had good and bad sides, but the thing I kept fighting was not the app. It was deciding where a note belongs.

I wrote a short note in my Obsidian vault in April about this. Most of it is just a few sentences: folder structure is hard, and when the folders are wrong, maybe it's better that they don't exist at all. In the moment of learning, we usually don't know where the note belongs. Obsidian's daily note gave me a simple escape: dump everything there, and if I get the chance later, organize it.

And if I never organize it, maybe that means it wasn't important enough to me to give it priority. I'm still not entirely sure that's a good rule or just a convenient way to avoid cleaning up, but it has made writing much easier.

## The folder tax

Requiring myself to choose a category before writing is a tax on the thought itself. I paid that tax for years without noticing. I would open Obsidian, stare at the folder tree, think "where does this go?", and then the thought would be gone — or I'd save it "later" somewhere and never come back.

What I'm trying now is deliberately boring: write first, decide later. Notes don't need a home yet. A daily note is a good enough home. You can always move something later, or never.

I also noticed that the things in my vault that were most useful later were usually short fragments, not polished essays. A few lines, a link, a question I didn't want to forget. That's not a system I designed. It's just what survived when the friction was low enough.

## How I capture notes now

My vault has changed enough over the years that I've accumulated a few small habits. They aren't a method anyone else has to follow; they're just what works for me right now.

We stopped using folders as the main organization. I still have some folders, but the default is the daily note. When I read a physical book, I mark the important paragraph and copy it later, with at least one line of my own take on it. When I'm in a class or watching a talk, I write small atomic notes instead of long linear pages, and I try to link them to something I already know. If typing feels too slow, I use voice-to-text to get the idea out, then maybe clean it up later.

A few technical features of Obsidian have helped more than I expected: tags like `#topic`, wikilinks like `[[some idea]]` even when that note doesn't exist yet, and checkboxes for small tasks inside a note. They let me mark meaning while writing without leaving the page or deciding on a structure.

I've also been experimenting with a short evening brain dump — writing down what's unfinished and three small things that went well, like a nightly review. I'm not consistent with it. But I notice that when I do it, my mind has less trouble letting go of open loops. Maybe that's the Zeigarnik effect doing its thing, or maybe it's just the relief of not carrying everything in my head until I sleep.

## Why I keep coming back to writing

I'm not a productivity coach, and I don't write notes because I'm a perfectly organized person. I write notes because — as I wrote in my vault once — note-taking is not reporting on your thinking; it is thinking. Put a thought into a sentence and you quickly find out whether it can survive outside your head. Most of the time it can't, or it becomes something different and better.

Writing also gives my future self something to find. I can link old notes together and notice patterns I would never see in the moment. And now that AI tools can search a vault, the notes I wrote months ago become useful again: they can be retrieved, connected, or questioned. A note you never wrote cannot be found by anyone, human or AI.

## AI as a patient janitor (still figuring this out)

I'm curious about using AI to organize notes, because organization is the part I keep postponing. But I don't want AI to become another place where thoughts disappear. The notes should stay in my vault, as plain Markdown; AI should help me find and connect them, not rewrite my voice or invent links that aren't there.

With [Vault Hub](/en/blog/vault-hub) I've been experimenting with giving an agent tools like `search`, `read_note`, `edit_file`, and `note_links`. The edits require an `expected_hash` so an agent can't silently overwrite a file, and conflicts are surfaced instead of hidden. It's still early, and I don't know yet how much of my vault I want an agent touching. But the idea of letting a tool find related notes or tidy up links — like a patient janitor — feels more useful to me than letting AI write my notes for me.

## Still figuring it out

I don't have a finished system. Most days I just try to write the note now, in the daily note, without deciding where it belongs. Sometimes I organize it later. Often I don't. So far, the messy pile has been more useful than the perfect setup I kept imagining.

If you've found a way to make writing easier for yourself, I'd genuinely like to hear it. I'm still learning this one.
