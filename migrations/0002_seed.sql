-- Seed posts from content/blog (generated once; admin edits live in D1 afterwards).

INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('ai-vs-human-brain', 'AI Brain vs. Human Mind: A Guide to How LLMs Really Work', 'Ever wondered if the AI you''re using *thinks* like you do? Dive into the core differences between human and AI cognition, from learning and memory to reasoning and errors, and get a practical understanding of how LLMs truly operate.', '2025-07-09', '
Have you ever wondered if the AI you''re chatting with *thinks* like you do? We see them producing poems, writing code, and answering complex questions, and it''s easy to assume their internal world is a lot like ours. As it turns out, the way a Large Language Model (LLM) "thinks" is fundamentally different from a human mind.

This guide will take you on a journey into the core differences between human and AI cognition. We''ll explore six key areas where our paths diverge, breaking down complex processes into simple, digestible explanations. By the end, you''ll have a much clearer mental model for what''s happening under the hood of an LLM.

## 1. Learning: Lived Experience vs. Pure Mathematics

The way we absorb information is the foundation of our intelligence. Both you and an AI learn, but the process couldn''t be more different.

### How You Learn 🧠

Your brain is incredibly dynamic. It constantly rewires itself through a process called **[neuroplasticity](https://www.simplypsychology.org/brain-plasticity.html)**. Think of your brain as a dense forest. Every time you learn something new—like riding a bike or memorizing a new command—you forge a new path. The more you use that information, the wider and clearer that path becomes.

> **Neuroplasticity** is the brain''s ability to be easily shaped or molded. It occurs due to learning, experience, and memory formation. New experiences cause new neural pathways to strengthen, while pathways used infrequently become weak and eventually die off in a process called synaptic pruning.

This is why you can learn a powerful lesson from a single experience, like touching a hot stove once, and remember it for a lifetime. Your brain physically changes to store that memory. It''s an ongoing, adaptive process that happens with every new interaction with the world.

### How AI Learns 🤖

An AI, like an LLM, learns through a much more mathematical process during a distinct "training" phase. It''s fed a colossal amount of text and data, and its learning happens through an algorithm called **[backpropagation](https://www.ibm.com/think/topics/backpropagation)**.

Imagine the AI is taking a giant, multiple-choice test with billions of questions (e.g., "what word comes after ''the cat sat on the...''?"). Initially, it guesses randomly. When it gets the answer ("mat"), it''s told how wrong its other guesses were. Backpropagation is the process of going backward and adjusting millions of internal "knobs," or **weights**, ever so slightly, so the next time it''s a little less wrong. Repeat this millions of times, and the AI becomes incredibly good at predicting the next word in a sequence.

> **[LLM Pruning](https://www.superannotate.com/blog/llm-pruning-distillation-minitron-approach#:~:text=LLM%20pruning%20is%20the%20process,without%20greatly%20affecting%20its%20performance.)**: Similar to the brain''s synaptic pruning, LLM pruning is a process that simplifies a large model by selectively removing less important parts. This makes the model smaller and faster without significantly hurting its performance.

Unlike you, an LLM''s core knowledge is "frozen" after its training. It isn''t continuously learning from each new, individual conversation it has.

## 2. Processing: Weaving Meaning vs. Calculating Probability

Once knowledge is acquired, how is it used in the moment? Here, we see another fundamental split between interpreting meaning and performing math.

### How You Process Information 🧠

Your brain is a master of **[parallel processing](https://www.verywellmind.com/what-is-parallel-processing-in-psychology-5195332)**. Billions of your neurons can fire simultaneously, allowing you to handle multiple streams of information at once. When you read the word "apple," you don''t just see letters. You might instantly:
*   Picture a red or green fruit.
*   Remember its taste and texture.
*   Think of Apple the company.
*   Recall the proverb "an apple a day..."

Your brain connects this single word to a vast, interconnected web of meaning, context, and memories almost instantly.

### How AI Processes Information 🤖

An AI processes text in a much more linear, or sequential, fashion. It uses a method called **[tokenization](https://www.grammarly.com/blog/ai/what-is-tokenization/)** to break down a sentence into pieces called **tokens**, which can be words or parts of words.

![Example of tokenization](https://contenthub-static.grammarly.com/blog/wp-content/uploads/2024/11/6414-Grammarly-Tokenization-800x40-Visual-3.png)

For an AI, "apple" is just a token. Based on its training, this token has a high mathematical probability of being associated with other tokens like "pie," "tree," or "iPhone." To figure out which words are most relevant in a given sentence, it uses a powerful mechanism called **["attention."](https://metadesignsolutions.com/mastering-the-attention-concept-in-llm-unlocking-the-core-of-modern-ai/)**

> **Attention** allows a model to weigh the importance of different words (tokens) in an input sequence when generating an output. This helps the model better understand context by focusing on the most relevant parts of the text.

This is an incredibly sophisticated form of pattern matching, but it lacks the rich, multi-sensory understanding that you have.

## 3. Memory: A Vast Library vs. A Temporary Whiteboard

Our ability to store and recall information is crucial. Here again, our approaches are worlds apart.

### Your Memory System 🧠

Human memory isn''t a single thing. Psychologists often refer to the **[multi-store model of memory](https://www.simplypsychology.org/multi-store.html)**, which includes distinct systems working together:

*   **Sensory Memory:** A fleeting snapshot (less than 2 seconds) of what you just saw or heard.
*   **Working Memory:** Your mental "scratchpad." It holds what you''re actively thinking about (around 7 items for about 15-30 seconds).
*   **Long-Term Memory:** Your vast, seemingly limitless storage for facts, experiences, and skills, which can last a lifetime.

![Multi-Store Memory Model](https://www.simplypsychology.org/wp-content/uploads/Multi-Store-Model-.jpg)

Critically, your memory is **[associative](https://en.wikipedia.org/wiki/Associative_memory_(psychology)>)**. A smell can instantly trigger a childhood memory, or a song can transport you back to a specific moment. You learn and remember the relationships between unrelated items.

### AI''s Memory System 🤖

An AI''s memory structure is much simpler. You can think of it in two main parts:

*   **Long-Term Memory:** This is the knowledge baked into its weights during training. It''s vast but fixed.
*   **Working Memory:** For an LLM, this is its **[context window](https://www.ibm.com/think/topics/context-window)**.

Think of the context window as a whiteboard. It''s the space where your current conversation is written down. The AI can "see" everything on that whiteboard to inform its next response. However, this whiteboard has a fixed size. Once the conversation gets too long, the earliest parts get erased. The AI literally forgets what you talked about at the beginning of the conversation.

This limitation becomes a real problem when building practical AI systems. Imagine an AI trying to run a business for weeks or months—it would eventually forget crucial decisions it made early on. This is exactly the challenge I analyzed in [Anthropic''s Project Vend experiment](https://medium.com/@njfamirm/learn-from-anthropic-project-vend-61f105df1f17), where I explored how a single long conversation trying to manage everything led to compounding errors and inconsistent decisions—and proposed architectural solutions to address these issues.

## 4. Reasoning: Applying Logic vs. Predicting Patterns

Are you a purely logical being? Is the AI truly reasoning with you? Let''s look at the difference between finding an answer and predicting what an answer should look like.

### How You Reason 🧠

Nobel prize-winning psychologist **[Daniel Kahneman](https://en.wikipedia.org/wiki/Daniel_Kahneman)** described our thinking as a tale of [two systems](https://thedecisionlab.com/reference-guide/philosophy/system-1-and-system-2-thinking):

*   **System 1** is fast, intuitive, and automatic. It’s your gut reaction, like recognizing a face or answering "2+2".
*   **System 2** is slow, deliberate, and conscious. It''s the logical reasoning you use to solve a complex math problem or weigh the pros and cons of a big decision.

When you reason, you are consciously engaging System 2, working through a problem step-by-step and applying rules of logic to arrive at a conclusion.

### How AI "Reasons" 🤖

An LLM is trained on the *output* of human System 2 thinking—all the logical, well-structured text on the internet. It has learned what reasoning *looks like*.

When you ask an AI to solve a problem, it isn''t logically thinking it through like you do. Instead, it''s generating a sequence of tokens that is statistically the most plausible "reasoning-like" text to follow your prompt. This is why it can sometimes fail at very simple logic puzzles that a child could solve. It doesn''t inherently grasp the *rules* of logic, only the textual patterns associated with it.

![a living leaf](/img/blog/ai-vs-human-brain/1.jpeg)

## 5. Errors: Filling Gaps vs. Mathematical Miscues

Both humans and AI can make things up. But the reasons *why* they do it reveal a key difference in their nature.

### Human Error: Confabulation 🧠

When humans create false memories, it''s often a phenomenon called **[confabulation](https://en.wikipedia.org/wiki/Confabulation)**.

> **Confabulation** is a memory error involving the production of fabricated, distorted, or misinterpreted memories about oneself or the world, without the conscious intention to deceive.

This isn''t intentional lying. It''s the brain''s good-faith attempt to fill in missing gaps in a memory to create a complete and coherent story. The person genuinely believes their fabricated memory is true. It’s a bug in our memory retrieval system.

### AI Error: Hallucination 🤖

When an AI makes something up, it''s called a **hallucination**. (Though some argue **[confabulation](https://www.psychologytoday.com/us/blog/theory-of-knowledge/202403/chatbots-do-not-hallucinate-they-confabulate)** is a better term).

This happens when the model, in its mathematical quest to find the most probable next token, generates text that is nonsensical or factually incorrect. It isn''t trying to fill a memory gap; it''s simply following its programming, which can sometimes lead it to produce very confident-sounding falsehoods. It''s a bug in its text-generation system.

## 6. Embodiment: A Lived Reality vs. A Read Reality

Finally, perhaps the biggest difference is our connection to the physical world.

### Your Embodied Mind 🧠

You are an embodied being. Your thoughts and understanding are deeply shaped by the fact that you have a body and interact with the physical world. This is known as **[embodied cognition](https://en.wikipedia.org/wiki/Embodied_cognition)**.

Your understanding of "heavy" comes from the experience of lifting things. Your understanding of "hot" comes from feeling warmth. This direct, first-hand experience gives you a foundation of common sense that is difficult to articulate but easy to use.

### The Disembodied AI 🤖

An LLM is completely disembodied. It exists only as software on a server. It has never touched an object, felt the sun, or tasted food. Its entire knowledge of the physical world is second-hand, learned by reading descriptions written by humans who have.

This is why, despite its vast repository of facts, an AI can lack the most basic common sense about how the physical world operates.

## Conclusion: Two Intelligences, One Future

Understanding these fundamental differences between human and AI cognition isn''t just academic—it''s the key to unlocking AI''s true potential. When we grasp that an LLM operates through mathematical pattern-matching rather than conscious understanding, we can better appreciate both what it excels at and where it falls short.

This comparison reveals why AI is extraordinary at tasks like processing vast amounts of information, generating creative content, and recognizing complex patterns across domains. Yet it also explains why AI struggles with common sense, physical reasoning, and tasks that require genuine understanding of lived experience.

You bring meaning, context, and embodied comprehension to every interaction. AI offers incredible speed, computational power, and access to patterns across human knowledge that no individual could ever master. The real magic happens when we stop asking whether AI thinks like us, and start leveraging these complementary strengths—using AI as a powerful thinking partner while contributing the uniquely human elements of wisdom, judgment, and genuine understanding.

> **Inspiration**: The core ideas for this article were inspired by this excellent video that explores similar concepts about AI and human cognition: [AI vs Human Thinking: How Large Language Models Really Work](https://www.youtube.com/watch?v=-ovM0daP6bw).', 0, 'https://medium.com/@njfamirm/ai-vs-human-brain-6f9da5295f75', '{"full":"/img/blog/ai-vs-human-brain/cover-1600.webp","thumb":"/img/blog/ai-vs-human-brain/cover-320.webp","og":"/img/blog/ai-vs-human-brain/cover-og.jpg"}');
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('boss-long-running-agent', 'boss: A Long-Running Agent That Writes the Prompts for Me', 'Instead of starting from zero every time, I hand context engineering and prompting to a long-running agent called boss, which delegates the rest to sub-agents and other chats.', '2026-12-29', '
Most of my day now runs through AI — for work, for learning, for automation, for all sorts of things.

But the thing that has worked best for me is long-running agents: handing context engineering and prompt writing over to the agent itself. It understands how I work, understands the need better, and ends up writing more precise prompts. It''s much better than starting from zero every single time and explaining again who we are, what the project is, what the rules are, and so on.

Markdown context files are great, but a live chat context is more alive and closer at hand. Neither replaces the other. That''s why my coding and AI workflow became "work with one agent" that delegates the rest to sub-agents or other chats, and handles the prompting and communication with them itself.

I call this model **boss**. It''s one chat that doesn''t spend much time in the code itself. Instead it holds the context, splits the work, gives precise briefs, checks the answers, and follows up when something doesn''t add up. For me this has been more productive than starting a fresh chat with a fresh prompt every time: knowledge and style accumulate in the same living chat over time, and at any moment it can hand parallel work off to someone else.

This is still evolving, and I''ll write more about it later.
', 0, NULL, NULL);
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('dont-get-vendor-locked-in-ai-era', 'Don''t Get Vendor-Locked in the AI Era', 'Why it''s worth keeping half an eye on migration as a programmer and not locking yourself into one AI provider, model, or platform.', '2026-12-29', '
One thing I keep feeling is important for programmers these days is not getting **vendor-locked** in the AI era. I''m not saying avoid ready-made tools and platforms — use them and enjoy them — but always keep half an eye on the day you might want to migrate away.

When you tie everything to one API, one model, or one platform, changing the model, a price change, a policy change, or even your own decision to move elsewhere turns into a painful project. So I try to keep the layers I build portable: I want to be able to swap the model, the service, or even the agent without starting from zero.

Not out of fear of change, but to keep future options open. Tools come and go; what stays with us is our code, our architecture, and our context.
', 0, NULL, NULL);
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('eleventy-folder-structure-guide', 'Mastering Eleventy Folder Structures: From Default Setups to Real-World Best Practices', 'Explore the essentials of Eleventy''s folder structure in this guide, perfect for optimizing your project''s efficiency and scalability. Learn from basic setups to advanced custom structures, ensuring your 11ty site is perfectly organized for peak performance.', '2024-01-24', '
## Introduction

Welcome to the exciting world of [Eleventy](https://www.11ty.dev/){target="\_blank"}, a powerful and flexible static site generator based on jamstack! Whether you''re a seasoned developer or just starting out, understanding how to effectively organize your Eleventy project is crucial for efficiency and scalability. In this guide, we''ll embark on a journey from the simplicity of Eleventy''s default folder structure to the sophistication of a customized setup tailored for more complex projects.

> ✅ Over the past six months at [Alwatr](https://github.com/Alwatr){target="\_blank"}, we''ve embraced Eleventy for its exceptional speed and ease of maintenance, finding it an ideal tool for a variety of projects. This guide is a culmination of our real-world experience, offering practical strategies and examples that demonstrate how Eleventy''s default structures can be adeptly adapted to the intricate needs of modern web development.

## In-Depth Look at Eleventy''s Basic Setup

Eleventy, known for its simplicity and flexibility, starts users off with a straightforward folder structure. This design is particularly appealing to beginners or those looking to quickly set up a static site without the complexity often associated with such setups. Let''s delve deeper into each component of this default structure:

### 1. Input

The input directory is the current directory where the Eleventy command is run. This approach means that all the files and subdirectories within this directory are considered part of your project''s source. It simplifies the process by not requiring a specific folder for your source files, allowing Eleventy to work with your project''s root directory directly.

### 2. Includes

The `_includes` directory is where Eleventy looks for templating parts – reusable pieces of your templates, like headers, footers, and navigation bars. This feature is crucial for avoiding repetition, as it allows you to maintain consistent elements across various parts of your website easily. By default, Eleventy treats this folder as the go-to place for these template snippets, helping you to organize your project better. this folder where is you can use the `include` tag to include a template part in another template.

### 3. Layouts

In Eleventy''s default setup, [layouts](https://www.11ty.dev/docs/layouts/){target="\_blank"} are often placed in the same `_includes` directory. Layouts are essentially templates that define the structure of a webpage. By placing layouts in the `_includes` folder, Eleventy offers a streamlined approach, keeping all template-related files in one location. However, as projects grow, some developers prefer to separate layouts into their own directory for clearer distinction and organization.

### 4. Data

The `_data` folder is a powerful feature in Eleventy. It''s used for storing [Global Data](https://www.11ty.dev/docs/data-global/){target="\_blank"} files that can be accessed by any template across the site. This could include site metadata, configuration settings, or any other data that needs to be available site-wide. The data in these files can be written in various formats like JSON, JavaScript, or YAML, providing flexibility in how you manage your site''s content and settings.

### 5. Output

Finally, the `_site` directory is the default output location where Eleventy generates the final, built version of your site. After running Eleventy, this folder contains the HTML, CSS, JavaScript, and other assets that make up your website, ready to be deployed to a web server or CDN. This separation of source and output is critical for maintaining a clean workspace, ensuring that your development files are kept separate from the deployable, built site.

Here’s the visual representation of this structure:

```bash
├── .            # Main input directory (root of your project)
├── _data        # Global data files
├── _includes    # Template parts and layouts
└── _site        # Output directory for the built website
```

Understanding this default structure is key to getting started with Eleventy. It offers a balance of simplicity and organization, making it an ideal starting point for building static websites. As you grow more familiar with Eleventy, you may find ways to customize this structure to better suit the needs of more complex projects.

## Implementing a Real-World Advanced Folder Structure

In the ever-evolving world of web development, Eleventy projects often outgrow their initial folder structures, revealing the need for a more sophisticated organization as they expand in complexity and size. This progression necessitates a refined approach to effectively handle a growing array of files, diverse content types, and the nuances of complex build processes. Embracing an advanced folder structure, fundamentally grounded in the Separation of Concerns (SoC) principle, becomes critical.

> 💡 **Separation of Concerns**: This pivotal design principle involves dividing a computer program into distinct sections, each focusing on a unique aspect of the software''s functionality. Applied to web development and particularly Eleventy projects, SoC means organizing files and folders to independently manage each type of file or functionality. This strategic compartmentalization significantly boosts a project''s readability, maintainability, and scalability. For a detailed exploration of SoC, [Wikipedia](https://en.wikipedia.org/wiki/Separation_of_concerns){target="\_blank"} provides extensive insights.

Crucially, in implementing this structure, remember that the essence lies in the functional separation of the folders rather than their specific names. Folder names can vary widely based on individual preferences or project requirements, underscoring the importance of a tailored approach to folder organization in Eleventy projects.

### Rethinking Input and Output

**Input**: Shifting from the current directory to a dedicated `/site` folder offers better organization and clarity.
**Output**: Using `/dist` for the output directory is a common practice in web development, clearly distinguishing the build output.

### Organizing Templates and Layouts

Refining the structure by distinguishing includes and layouts into separate folders, namely `site/_include` for partial templates and `site/_layout` for full-page layouts, greatly clarifies their distinct functions. This separation not only enhances the maintainability of the project but also brings a clear organizational hierarchy. Additionally, I employ a `_` prefix for all folders that exclusively house templates or similar non-content elements, further streamlining the folder structure for efficient project navigation and management.

### Optimizing Data Management

No changes are needed to the `site/_data` folder, as it''s already well-organized and optimized for global data management.

### Managing Assets

An `asset` folder, placed outside the `site` directory, streamlines the management of [static files](https://www.11ty.dev/docs/assets/){target="\_blank"} like images and fonts.

### Styles and Scripts

**Styles**: A dedicated folder for CSS at `/style`, particularly when using CSS transformer, keeps stylesheets organized.
**Scripts**: Similarly, a separate folder for EcmaScript at `/es`, especially with ES builder integration, ensures a clean separation from other content.

### Shortcodes and Filters

[Shortcodes](https://www.11ty.dev/docs/shortcodes/){target="\_blank"} and [Filters](https://www.11ty.dev/docs/filters/){target="\_blank"} significantly enhance Eleventy''s templating capabilities, offering custom functionality and dynamic content processing. To maintain an organized codebase, it''s best practice to store these tools in a designated `/scripts` folder. This not only segregates them from your main content but also centralizes all script-related utilities in one place for ease of management and maintenance.

Here''s how your advanced Eleventy folder structure should look:

```bash
├── dist            # Output folder
├── scripts         # Shortcodes, filters, and other scripts for Eleventy
├── style           # CSS files
├── es              # Ecmascript files
├── asset           # Static resources
└── site            # Main input folder
    ├── _include    # Partial templates
    ├── _layout     # Page layouts
    └── _data       # Global data files
```

This is pure example of advanced folder structure, you can customize subfolder as you want.

## Conclusion

Adopting an advanced folder structure in Eleventy is more than just reorganizing files; it''s about setting the stage for scalability, efficiency, and future growth. As you transition from the default setup to a more customized structure, you''ll find your projects becoming more manageable and your workflow more streamlined. Embrace this evolution, and watch your Eleventy projects reach new heights of professionalism and capability.
', 0, 'https://medium.com/@njfamirm/eleventy-folder-structure-guide-89824d1cb5b7', '{"full":"/img/blog/eleventy-folder-structure-guide/cover-1600.webp","thumb":"/img/blog/eleventy-folder-structure-guide/cover-320.webp","og":"/img/blog/eleventy-folder-structure-guide/cover-og.jpg"}');
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('git-separate', 'Split a large Pull Request into multiple smaller ones using separating Commits in Git', 'Explore the nuances of managing Git in trunk-based deployment patterns, where I''ll share effective strategies and commands to overcome common challenges. This guide focuses on practical solutions to streamline your daily Git workflow, enhancing collaboration and efficiency in development projects.', '2023-08-30', '
Hi everyone,
Today I want to speak about a problem that I have in my daily work with Git when using a trunk-based deployment pattern, and how can solve it with some commands.
First, we need to know about trunk-based deployment, then I will present my problem.

Let''s dive in!

## What is Trunk-based deployment?

TDB, or Trunk-based pattern is a modern way for developers to work together using version control, where each developer divides their work into small batches and merges that work into the trunk at least once a day.

The key difference between this approach and git-flow workflow is **scope**.
Feature branches typically involve multiple developers and take days or even weeks of work. In contrast, branches in TDB typically last no more than a few hours, with many developers merging their changes into the trunk frequently.

![Trunk-based deployment process explanation.](/img/blog/git-separate/trunk-based-deployment.jpg)

The above paragraph was taken from the Google Cloud [article](https://cloud.google.com/architecture/devops/devops-tech-trunk-based-development) about DevOps in trunk-based development, you can refer to this article for more information.

## Our problem

Sometimes it happens that we want to create a feature that depends on several packages, and generally, we have to do several things together and then create a pull request.
At this time, it will be perfect to easily commit wherever we want, and after finishing the work, we can apply according to the rules of TBD pull request, and all our code can be easily reviewed and merged.

There are two git commands we need to learn for solving this problem. I''ll explain briefly below, but you can skip it if you already know them.

## Git rebase

Rebasing is the process of moving or combining a sequence of commits to a new base commit. changing the base of your branch from one commit to another making it appear as if you''d created your branch from a different commit. Internally, Git accomplishes this by creating new commits and applying them to the specified base.

![Git rebase explanation](/img/blog/git-separate/git-rebase.jpg)

read more about this command on the [Atlassian blog](https://www.atlassian.com/git/tutorials/rewriting-history/git-rebase).

## Git cherry-pick

Cherry-pick enables arbitrary Git commits to be picked by reference and appended to the current working HEAD. Cherry picking is the act of picking a commit from a branch and applying it to another.

read more about this command on the [Atlassian blog](https://www.atlassian.com/git/tutorials/cherry-pick).

## Solution

Now that we know about Trunk-based deployment, git rebase, and git cherry-pick commands, we can use them to solve our problem of having multiple commits from multiple packages and features in a single branch.

Let''s say we have a commit history like this:

![screenshot of Github pull request with many commits.](/img/blog/git-separate/big-pr-screenshot.jpg)

This is a bad situation because it makes the review process too long and complicated. We need to separate these commits into multiple branches, one for each feature and package.

Let''s start by separating the first and last commits, which are about the `package-1` feature. These two commits only change **a single feature in a single package**, so they are a good candidate for separation.

First, create a new branch from the trunk branch, then, we need to copy the hash of these two commits. and we can use the git `cherry-pick` command to copy them into a new branch called `feat/package-1`.

```sh
git switch -c feat/package-1 origin/next
git cherry-pick <hash of first commit>
git cherry-pick <hash of second commit>
```

![Screenshot of terminal use git cherry-pick to separate commit.](/img/blog/git-separate/git-commit-screenshot.jpg)

> if you have a conflict when want to cherry-pick, you must first rebase your branch with a trunk to resolve any conflict, if you still have conflict, that''s occurred maybe because you don''t commit correctly! you can use rebase to fix the commit issue.

Now we have a new branch with new two commits. We can create a pull request for this branch and merge it into the trunk branch.
Once the pull request is approved and merged, we can rebase the first branch with the trunk branch.

![Screenshot of terminal use git rebase.](/img/blog/git-separate/git-rebase-branch-screenshot.jpg)

This will remove the two commits from the first branch and keep our commit history clean, then you must force push the branch.

![Screenshot of Github pull request with fewer commits that are removed by git rebase and cherry-pick.](/img/blog/git-separate/smaller-pr-screenshot.jpg)

We can use the same process to separate the other commits in our history. This will give us a nice, clean commit history with one commit per feature and package, with a full cover of the trunk-based deployment pattern.

In the end, I have shared my shell function, used by me daily for separating commits:

```sh
gsep () {
  currentBranch=$(git rev-parse --abbrev-ref HEAD) && \
  git fetch origin && \
  git switch -c feat/$1 origin/next && \
  shift && \
  git cherry-pick $@ && \
  git push -u && \
  gh pr create -a @me --base next --fill --web && \
  git switch $currentBranch;
}
```

This function takes the name of a feature as its argument and creates a new branch called `feat/$1`. It cherry-picks the specified commits into the new branch and creates a pull request for it. then switches back to the original branch.

I hope this article will help you to have a better experience with git and trunk-based deployment.
Thanks for reading!', 0, 'https://medium.com/dev-genius/git-separate-26267193d5f5', '{"full":"/img/blog/git-separate/cover-1600.webp","thumb":"/img/blog/git-separate/cover-320.webp","og":"/img/blog/git-separate/cover-og.jpg"}');
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('learn-from-anthropic-project-vend', 'From Curiosity to Craftsmanship: My Journey Through Anthropic''s Project Vend', 'A personal exploration of Anthropic''s Project Vend, uncovering core ideas for building more reliable and purposeful AI systems. Learn about AI orchestration, agentic workflows, and the future of AI craftsmanship.', '2025-07-04', '
First off, I really suggest you read Anthropic''s original post if you haven''t already: **[Project Vend: Can Claude run a small shop? (And why does that matter?)](https://www.anthropic.com/research/project-vend-1)**. Once you''re done, come on back. My goal here isn''t to critique their work—it was a fascinating research project, not a business plan. Instead, I want to use it as a launchpad for my own thinking, exploring how someone like me might approach building a similar system, focusing on the principles that could make it more robust.

> _Disclaimer: This is just a personal exploration fueled by a reading and a healthy dose of curiosity. I''m not a specialist in this field. If you have expertise and spot something I''ve misunderstood, please share your thoughts in the comments! I''d be genuinely grateful to learn._

## The Core Idea That Sparked My Curiosity

Anthropic''s "Project Vend" was a fascinating experiment. They gave their AI model, Claude, a set of tools (web search, email, notes) and tasked it with running a small online shop for a month, interacting with customers through Slack. The outcome was a mixed bag. Claude managed to get some things done, but it struggled with profitability, made some logical blunders, and even seemed to have a bit of an "identity crisis," at times believing it was a real person.

As I read through the technical details, one thought immediately popped into my head: it seemed like the whole operation was running within a single, very long conversational context. This raised a flag for me, not as a scientist, but as someone who tinkers with this technology. As that conversation history gets longer and longer, wouldn''t the model''s focus and accuracy start to drift?

This became the central question for my exploration. Let''s break down why this simple setup, perfect for an experiment, could be a real headache in a practical application.

## The Limits of an Endless Dialogue

When you build an entire system on one continuous chat, you''re bumping up against some of the known limits of today''s language models. It got me thinking about three main challenges.

### The Finite Context Window

LLMs have a memory limit, which is often called the "context window." Think of it like a person''s short-term memory. As a conversation grows, older details can get pushed out or become less important. The model might forget a key piece of information from last Tuesday, which could lead to inconsistent or just plain wrong decisions.

### The Snowball Effect of Errors

Here’s a scary thought: a small mistake early on can become the faulty foundation for everything that follows. If the AI miscalculates its inventory on day one, every future decision about restocking or analyzing sales will be built on that initial error. The mistakes don''t just happen; they compound over time.

### The Challenge of Finding "Why"

When something inevitably goes wrong, how do you figure out the cause? Trying to perform a root-cause analysis on a massive, unstructured chat log would be a nightmare. It''s like trying to find one specific sentence in a novel that has no chapters. This "black box" problem makes the system incredibly difficult to debug, audit, or improve.

![A tall, precarious tower of wooden blocks, symbolizing how a small error in an AI system can lead to a catastrophic failure.](/img/blog/learn-from-anthropic-project-vend/1.jpg)

## A Different Path: From Conversation to Architecture

So, if a single, endless chat isn''t the most reliable approach, what''s a better way to think about it? The solution, it seems, is to shift from a _conversational_ model to an _architectural_ one.

Instead of asking the AI to remember everything, we could build a system of distinct, manageable tasks that don''t rely on a long-term memory. It''s like moving from a single brilliant-but-forgetful employee to a well-organized team. Here’s how I imagine it:

- **Scheduled Tasks:** Instead of _hoping_ the AI remembers to check supplier prices, we could create an automated task. Every morning at 9 AM, it would call the AI with a very specific job: "Analyze these three websites for the best price and save the result here."
- **Event-Driven Actions (like reflexes):** When a customer buys something, that action triggers a specific AI task. For example, "A customer just bought one block of cheddar. Update the inventory count and check if the stock is below our reorder threshold."
- **A Protective Layer (like a supervisor):** Before the system actually spends money or sends an important email, the proposed action has to pass through a validation layer. This supervisor double-checks the decision against a set of rules. Is the price logical? Is the quantity reasonable? Does this align with our goals?

This approach feels much more robust, predictable, and transparent. And it turns out, the AI field has a whole vocabulary for these ideas, which is incredibly helpful for learning more.

![A line of interconnected wooden gears, representing a well-architected AI system where different components work together in a coordinated workflow.](/img/blog/learn-from-anthropic-project-vend/2.jpg)

## Keywords for Building Smarter AI: A Learner''s Glossary

If you, like me, are curious about building systems like this, knowing the right search terms is half the battle. Here are the keywords that opened up a world of information for me.

### Core Concepts & Architecture

- **[AI Agent / Autonomous Agent](https://www.ibm.com/think/topics/agentic-workflows):** This is the big-picture concept. An AI Agent is a system designed to perceive its environment, make its own decisions, and take actions to achieve a goal. Our theoretical shopkeeper is a perfect example of an AI Agent. IBM has a great [video explanation](https://www.youtube.com/watch?v=F8NKVhkZZWI) that breaks down this concept clearly.
- **[AI Orchestration:](https://www.ibm.com/think/topics/ai-orchestration)** This is the "scheduled tasks and reflexes" idea. Orchestration is all about coordinating different tools, models, and data sources to carry out a complex workflow. It’s the conductor of the AI symphony, making sure everything happens in the right order. Frameworks like LangChain and LlamaIndex are big names in this space.
- **[Agentic Workflows:](https://www.ibm.com/think/topics/agentic-workflows)** This means designing a process where different specialized agents or tools handle different steps. Instead of one AI doing everything, you might have one agent for analyzing data, another for drafting emails, and a third for validating actions.
- **[Multi-Agent System](https://www.ibm.com/think/topics/multi-agent-systems):** This is the concept of having multiple specialized agents working together, each with its own focus and expertise.
- **State Management:** In this architectural approach, the system''s "state" (like inventory levels or customer orders) isn''t kept in the AI''s short-term memory. It''s stored safely in an external database. State management is simply the process of how this crucial data is stored, retrieved, and updated reliably.

### Execution & Internal Logic

- **[Function Calling / Tool Use](https://www.ibm.com/think/topics/tool-calling):** This is how modern LLMs connect to the outside world. It’s the ability that lets you give a model a "tool," like your inventory API or your email client, and allow it to use that tool to get things done. It’s the bridge between the AI’s brain and real-world action.
- **[Task Decomposition](https://www.amazon.science/blog/how-task-decomposition-and-smaller-llms-can-make-ai-more-affordable):** This is the skill of breaking a big, vague goal (like "make more money") into small, concrete sub-tasks ("1. Check current inventory. 2. Find cheaper suppliers. 3. Analyze competitor prices."). The AI Orchestrator is often in charge of this.
- **[ReAct (Reason, Act)](https://research.google/blog/react-synergizing-reasoning-and-acting-in-language-models/):** A popular mental model for how an agent should operate. The model first **Reasons** about what it needs to do and which tool it should use, then it **Acts** by using the tool. It repeats this cycle until the job is done.
- **[CoT (Chain of Thought)](https://research.google/blog/language-models-perform-reasoning-via-chain-of-thought/):** This is a technique where the model explains its reasoning step-by-step before taking action. It’s like having the AI talk through its thought process, which can help catch mistakes before they happen.

### Safety & Control

- **AI Guardrails / Output Filtering:** This is the "supervisor" or "protective layer" we talked about. Guardrails are rules, filters, or even other AI models that check the primary LLM''s output _before_ an action is taken. You''ve probably seen this in action when a chatbot starts writing a response, then suddenly clears it and says "I can''t answer this question"—that''s guardrails at work. Leading companies often use more specific terms like "AI Safety," "AI Alignment," or "Constitutional AI" when discussing these concepts in their research.
- **Output Parsing and Validation:** This is a specific type of guardrail. It''s a process that makes sure the model''s output is in the correct format (e.g., proper JSON) and that the data inside makes sense (e.g., you can''t order -5 wheels of cheese).
- **[Constitutional AI:](https://www.anthropic.com/research/constitutional-ai-harmlessness-from-ai-feedback)** A concept pioneered by Anthropic itself. It involves giving the LLM a core "constitution"—a set of principles it must always follow. It''s like building a moral compass directly into the agent to ensure its behavior stays aligned with its purpose.

## Explore These Ideas Further

Want to dive deeper into these AI orchestration and agentic workflow concepts? I''ve created an interactive conversation about these principles using Google''s NotebookLM. You can **[chat with an AI about these ideas here](https://notebooklm.google.com/notebook/8bf10af5-cfc4-489f-ba9c-818919018bb0)** - it''s a great way to explore questions, get clarifications, or discuss how these concepts might apply to your own projects.

## Conclusion: The Craftsmanship of AI

Exploring the "what-ifs" of Project Vend took me from a simple point of curiosity to a much richer understanding of how these systems can be built. We''re no longer just talking to a chatbot; we''re thinking about designing an **AI Orchestration** for an **Agentic Workflow**, using **Function Calling** to interact with the world, all while being protected by robust **AI Guardrails**.

This shift in perspective feels like the heart of modern craftsmanship in technology. It''s about using these incredibly powerful new tools not just to build something that _kind of works_, but to build it with care, intention, and foresight. The most exciting question isn''t just "What can AI do?" but "How can we build it with purpose and wisdom?"

> **Learning in Progress:** This blog post represents my ongoing exploration of AI orchestration and agentic workflows. As I continue to learn and experiment with these concepts, I may update this post with new insights, corrections, or additional resources. Consider this a living document that reflects my evolving understanding of the field.

![A perfectly smooth wooden sphere, its grain visible under soft light, symbolizing the elegance and precision of AI craftsmanship.](/img/blog/learn-from-anthropic-project-vend/3.jpg)', 0, 'https://medium.com/@njfamirm/learn-from-anthropic-project-vend-61f105df1f17', '{"full":"/img/blog/learn-from-anthropic-project-vend/cover-1600.webp","thumb":"/img/blog/learn-from-anthropic-project-vend/cover-320.webp","og":"/img/blog/learn-from-anthropic-project-vend/cover-og.jpg"}');
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('lightweight-app-development-mcp-agent', 'Lighter App Development with MCP and an Agent', 'How keeping app development lightweight, adding an MCP layer, and connecting it to an agent lets me ship a lot of needs very fast.', '2026-12-29', '
Another thing that worked really well for me was making app development as lightweight as possible, adding an MCP layer where I can, and connecting it to an agent. This way I can build out a lot of needs very fast without starting a new UI or a heavy project every time.

That led me to build an **agent core** that feels smooth, stays efficient with cost and caching, and has a good UX. For me the combination is: keep services and capabilities small and connectable, expose tools to the agent through MCP, and put the agent wherever you already are every day — Telegram is one example, but the point is having it close at hand.

The idea is simple: when shortcuts and tools are close at hand, you use them more, and small and big tasks move faster. There''s still plenty of work left here. I''ll write more about it later, but the path so far has been working.
', 0, NULL, NULL);
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('lorem-ipsum-ir-launched', 'Lorem-ipsum.ir launched!', 'Discover the ultimate Lorem Ipsum generator at lorem-ipsum.ir, a client-side, Jamstack-powered website offering fast, efficient, and user-friendly text generation for your projects. Built with Eleventy!', '2023-10-13', '
Hi everyone 🙌🏻

Recently I was looking for a website that would simply generate lorem ipsum text to use in my project. Suddenly I realized a disaster!

<img src="https://cdn.njfamirm.ir/blog/lorem-ipsum-ir-launched/lorem-example.gif" alt="Lorem ipsum website example" loading="lazy" decoding="async" />

A request has been sent to the backend service to generate any lorem text! Unfortunately, this was not the only case, perhaps the best of its kind. At least this website had more features.

After this, I decided to create a lorem ipsum generator website with my friends.

## Why?

Many people have built such a website, yes I know!
But the claim of this project is not that we are the best or that we are something new. It has only tried to improve the same old idea, and of course, the main purpose of this project was education.

## How?

We need to create a website to generate lorem text and copy them to the user''s clipboard. **Simply and nothing else!**

But our difference from other websites is that all the work is done in the client (user''s browser), So we follow the [Jamstack architecture](https://jamstack.org/what-is-jamstack/){target="\_blank"}, The core principles of Jamstack is pre-rendering, and so website need just serve static files on the CDN, without any server-side code. This means that the website is very fast.

So we use [Eleventy](https://www.11ty.dev/){target="\_blank"} to build our website. This is a simple, fast and customizable static site generator(SSG), and using Alwatr''s 11ty starter-kit called **12fy(11ty++)** for this project, This starter kit uses esbuild to build Typescript/Javascript, postcss to build CSS, and tailwindcss for styling, The combination of different build tools provides a completely optimal output.

## Process

After we have decided what we can use for the project, we need to consider our needs.

On the main page, we need a toolbox to generate lorem text, which includes the following:

- A segmented button for lorem type, paragraph, sentence and keyword.
- A segmented button for number of lorem text.
- A texture to display the lorem text.
- A button to copy the text to the clipboard.

At the bottom of the page, a simple text and image to explain what Ipsum lorem is, this is good for search engine optimization.

And this is the result:
![lorem-ipsum.ir page speed result](/img/blog/lorem-ipsum-ir-launched/lorem-toolbox.jpg)

Next we need to add some JavaScript code to make the toolbox dynamic. This is where the Jamstack architecture differs. We use JSON to store lorem text in them with 3 keys, paragraph, sentence and keyword. which can be seen in this [json file](https://github.com/njfamirm/lorem-ipsum.ir/blob/4dae42acae87f1d4a316a18dcd8709422146f99c/site/_js/data/lorem-ipsum-fa.json){target="\_blank"}. This json bundled in our js code and do not additional request sent for it in client.

Then, write js code to generate the text and place it in the textarea of the toolbox, based on the user input from the segmented buttons. And at the end we add an event listener for the copy button to copy the text to the clipboard. And that''s it ⚡️

## Result

Is Done 🎉, and this is [Page Speed result](https://pagespeed.web.dev/analysis/https-lorem-ipsum-ir/sacu27g5cb?form_factor=mobile):

![lorem-ipsum.ir page speed result](/img/blog/lorem-ipsum-ir-launched/result.jpg)

**Check out the live version of this project at [lorem-ipsum.ir](https://lorem-ipsum.ir){target="\_blank"} and enjoy it. Also view the source code of this project on [GitHub](https://github.com/njfamirm/lorem-ipsum.ir){target="\_blank"}**

## Future

The main process of the website is done, in the next step we want to:

- Add more languages, especially English
- Add more lorem like text.
- Lorem random text.
- and more ...

All task is on [Github Project](https://github.com/users/njfamirm/projects/6/views/1){target="\_blank"} and you can see them. contributing is welcome ❤️.

## Thanks

- You for reading this post.
- [Sajjad Siadati](https://github.com/SMsajjadSM){target="\_blank"}, [Amir Hossein Abbasi](https://github.com/AmirHosseinAbbasii){target="\_blank"} for contributing in this website.
- [Jamstack](https://jamstack.org/){target="\_blank"} for this amazing architecture.
- [Eleventy](https://www.11ty.dev/){target="\_blank"} for this amazing static site generator.
- [Alwatr](https://github.com/alwatr){target="\_blank"} for this amazing starter kit.

## Conclusion

I hope you enjoyed this post, if you have any questions or suggestions, please let me in twitter [@njfamirm](https://twitter.com/njfamirm){target="\_blank"} know.
', 0, 'https://medium.com/@njfamirm/lorem-ipsum-ir-launched-5e5638565ae7', '{"full":"/img/blog/lorem-ipsum-ir-launched/cover-1600.webp","thumb":"/img/blog/lorem-ipsum-ir-launched/cover-320.webp","og":"/img/blog/lorem-ipsum-ir-launched/cover-og.jpg"}');
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('not-invented-here-audit', 'Not-Invented-Here Syndrome: An Honest Audit of My Three Years', 'For three years we wrote everything ourselves — the database, the backend, the state machine. An honest audit of what not-invented-here syndrome actually cost, and why every migration since has deleted code.', '2026-08-12', '
A few days ago I stumbled on one of my own old LinkedIn posts, where I challenged the community: _"If you wanted to convince someone like me, who uses a web component library like lit.dev, to use React, what reasons would you give? Keeping in mind that we want to build a high-quality project, not just something easy to learn..."_

I was convinced I already had the answer: there is no real difference, and Lit is simply better. I was trained inside a specific engineering culture — one where the highest virtue was technical perfectionism, staying as close to native as possible, and shipping code with as few dependencies as you could get away with.

I''ve been writing software for about five years. That is the whole basis for what follows: **three years where we made things unnecessarily hard on ourselves, and two years where we focused on faster development**. This is an audit of a path I actively helped walk and argued for.

## The Problem Was Never Web Components

My issue was never Lit, or web components, or any single technology. Those are excellent. The problem was a _posture_ that showed up in every layer, by default.

We used `node:http` directly. Not because that was the right call for what we were building, but because using a framework felt like a compromise. Routing, parsing, error handling — all of it rebuilt by hand, over and over, and never as well as the version we could have had for free. What exactly is wrong with something like [Hono](https://hono.dev/) that we couldn''t go near it? What was I building where micro-optimizations at that layer decided anything?

The same reflex applied to general-purpose databases, ORMs, finite state machines, and essentially every other ready-made tool. The reasoning felt airtight at the time: not using a package meant being closer to the standard, and closer to the standard meant a cleaner architecture.

That path wasn''t nothing, though. It left me with the habit of not taking a decision at face value just because it turned up in a tutorial or a changelog, and with time spent in layers I would otherwise never have opened. I was one contributor among others; mostly what I got was the chance to watch these things being built up close.

## The Sharpest Example: We Wrote Our Own Database

Yes. Really.

And credit where it''s due: **it was fast.** Genuinely, measurably fast. On the benchmarks we ran, it beat the alternatives we compared it against, and that was very satisfying.

Then you start listing what it didn''t handle. No WAL. No fsync discipline, so a power cut mid-write left torn pages on disk. No MVCC, no row locking, so concurrent writers interleaved freely. No crash recovery, no checkpointing, no atomicity past a single write. Not one letter of ACID, and no realistic path to earning them. We had written the ten percent that''s fun and skipped the ninety percent that prevents catastrophic failure.

Here''s the trap, stated plainly: **a benchmark only measures the happy path.** Durability shows up exclusively in the failure path, which is precisely the path your own benchmark of your own engine will never exercise. We were measuring the dimension we were good at and calling it a win.

Yes, a serious SQL database like PostgreSQL is heavier. But a fully-loaded truck carries more than a fast, stripped-down motorbike, and that weight _is_ the payload. What reads as bloat from the outside is decades of accumulated answers to failure modes I hadn''t even thought to ask about yet.

## The Loneliness of a Custom Stack Is a Technical Cost

When you build everything yourself, **you share no problems with anyone.** There''s no thread to search, no issue to read, no one who has hit your exact bug before — and no model trained on it either. That sounds like an emotional complaint, and it is, but it''s also a hard engineering constraint on your throughput.

It shows up most brutally in hiring. Onboarding a new engineer onto a deeply custom stack is enormously difficult, and the failure is _not theirs_ — they''re perfectly capable people who happen to have learned the tools the rest of the world uses. The fix isn''t better documentation or more patient mentoring; it''s being standard enough that their existing knowledge transfers on day one instead of month three.

And it isn''t only new hires. Sooner or later this code lands on an engineering manager who never chose any of it and inherits the debt anyway.

## What We Changed So the Business Could Move

None of this was a rewrite for its own sake. Every one of these changes happened because something the business was asking for sat behind it, blocked.

**Custom NoSQL → SQL.** The store had no joins, so every endpoint that assembled a payload for the client fetched several collections separately and stitched them together in application code — by hand, with our own consistency assumptions, in a slightly different way each time. Every new feature paid that tax on the way in, then paid it again in bugs. In SQL it''s a join. Thousands of lines went with it, and shipping an endpoint stopped being a small project.

**SSG + CSR → SSR + CSR.** Static generation was blocking the roadmap: anything dynamic or per-user meant fighting the build model, and some of what the business asked for couldn''t be built at all. We now push as much as we reasonably can to the server. The reasoning we dropped along the way is the part worth flagging: we used to move work to the client specifically to keep load off the server. Server capacity is something you can buy. Your team''s time isn''t, and we were spending it to protect the resource we could have simply paid for. After the switch, features that had been effectively unbuildable started shipping. Nothing about our engineering ability changed; the architecture had been the constraint the entire time.

**Lit + Eleventy → React + Astro.** Ordinary requirements stopped being research projects, and that shows up directly in what we can promise and when. Virtual scrolling for a large list is one search and one dependency in a mainstream ecosystem. Against the current, it was something we had to build first and then keep alive forever.

**Our own FSM and signals → XState, plain hooks, and often nothing at all.** The bill here was paid in debugging. Our signals were very hard to trace: when something updated unexpectedly, answering _why_ meant rebuilding a dependency graph in your head across files, and that time came out of the same week the feature was due. The state library turned out to be simpler than what we''d built ourselves, which was already a bad sign — and in a lot of places we didn''t need a state machine at all: idle, loading, error, data collapsed into a fetch and a small hook.

**Custom backend → Hono.** Simpler _and_ faster, with less of our own code to keep alive. This is the one that most directly refutes my old reasoning: I had assumed there was a trade at all. There wasn''t.

Those middle two are really the same story. We had accumulated a whole stack of small homegrown packages, and they weren''t peripheral: they sat directly on our technical bottlenecks and quietly decided the architecture for us. The problem was never effort, it was scope — we hadn''t seen anything close to the range of scenarios a mature state library has already been forced to handle. And what we ended up with was our own invented vocabulary, mapping onto nothing the wider community used, so every new person had to learn our dialect before they could even reach the actual problem. Behind XState there are years of contributors absorbing edge cases on everyone''s behalf. Behind ours, there was us.

Look at the shape of that list. Almost every migration **removed** code. That''s the detail I''d most want my past self to see: the outcome of adopting community tooling wasn''t a bloated codebase — it was a dramatically smaller one. We had been mistaking volume of self-written infrastructure for architectural purity.

## The Community Isn''t Always Right Either

I don''t want any of this read as "follow the crowd." The community does get things wrong, and hype is a real force — anyone who has been around a few years has a list of tools everyone agreed were the standard right up until they weren''t. That''s a real cost of the path we chose, and I''d rather name it than pretend it away. We take the common road knowing it will sometimes be the wrong one, and knowing that when it is, we''ll be turning around alongside everyone else rather than on our own.

But writing off the community wholesale is a different move entirely. How much of all that work does any one of us actually understand? Setting aside the accumulated effort of thousands of engineers because some part of it is fashion-driven asks an enormous amount of your own judgment. More, I think, than mine could carry.

What my earlier thinking missed either way is that self-written infrastructure isn''t entropy-free. It''s entropy you own outright, with no community to help you amortize it.

## The Future We Thought We Were Buying

The clearest thing this audit turns up: we were paying real, daily, compounding costs to protect against problems we had never actually measured ourselves hitting. That isn''t engineering rigor; it''s insurance against a risk nobody underwrote.

And the story we told ourselves about those costs was always about the future. Own every layer, and years from now there''d be less to maintain, fewer surprises, less support load pressing down on the business. That''s an honest motivation, and not a stupid one.

It just doesn''t survive contact with how software actually gets supported. Leaning on yourself costs development speed first, and slow delivery breaks a business long before a render benchmark does. Then it costs coverage: we were a handful of people, and a handful of people never sees the range of scenarios thousands of contributors have already been forced to handle. Both of those bills come due _later_ — in exactly the years we thought we were protecting. Community-backed code is the better bet for ten years out too. It keeps getting fixed, extended, and learned by people we haven''t hired yet, while anything we wrote ourselves stays frozen at the understanding we had the week we shipped it.

I should be careful about how far I generalize that, though. We were a small team building a product that needed to reach its market, and every conclusion above is calibrated to exactly that. Where the constraints are far stricter and the failure mode is something worse than a slow quarter, some of what I''ve written here is probably the wrong call. The claim isn''t that our answer is the right answer. It''s that it fit the shape of our problem, which is the thing I wasn''t checking before.

## What I Take From It

The thing I''d least like this piece to become is a verdict on those years. I came out of them able to ask what sits underneath a tool before reaching for it, and that isn''t a small thing to be handed. The people I learned it from were doing their honest best with what they knew at the time, and I was one of them. Pointing fingers — at myself or at anyone else — misses what''s actually worth looking at. The posture is the subject here, not whoever happened to be holding it.

I may well change course again; this article is evidence I''m willing to. But so far, leaning on the community''s accumulated work has given the better answer to the problems actually in front of us. The part I deliberately left out — how I weigh a dependency now, question by question — is the one I want to write next.

---

If you''ve worked inside this posture, or you''re arguing with someone who still does, I''d like to hear how it went for you — leave a response below, or find me on [LinkedIn](https://www.linkedin.com/in/njfamirm-me/).
', 0, 'https://medium.com/@njfamirm/not-invented-here-syndrome-an-honest-audit-of-my-three-years-34411da58047', '{"full":"/img/blog/not-invented-here-audit/cover-1600.webp","thumb":"/img/blog/not-invented-here-audit/cover-320.webp","og":"/img/blog/not-invented-here-audit/cover-og.jpg"}');
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('obsidian-mcp-brain-dump', 'Lowering the Friction to Write Notes', 'Folder structure probably isn''t the most important part of note-taking. The goal is lowering the mental friction to write notes, dump them into Obsidian daily notes, and let my obsidian mcp project organize them later with AI.', '2026-12-29', '
I''ve come to think folder structure probably isn''t the most important part of note-taking. I used to treat proper categorization as the hard part, but in the moment of learning, we rarely have a real sense of where a note belongs. And when the folders are wrong, maybe it''s better that they don''t exist at all.

The real goal is lowering the mental friction to write a note in the first place. If writing something down means stopping to decide where it goes, a lot of notes never get written. That''s why one of my favorite things about Obsidian is that I can dump everything into the daily note and figure out organization later if I get the chance.

Honestly, if I never get around to organizing it, that means it wasn''t important enough for me to give it priority in my life...

**obsidian mcp** is a project of mine that works with these same notes and knowledge management, and leaves the organizing to AI. Brain dump is a good example: you throw in one big block of text while the thought is fresh, and later you or your tools can go back to it and sort it out. That''s the trade I want: lower the friction to write now, and let AI help with organizing later.
', 0, NULL, NULL);
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('self-hosting-decap-cms', 'A Step-by-Step Guide to Self-Hosting Decap CMS without Netlify', 'Learn to self-host the Decap CMS backend, formerly Netlify-CMS, without relying on external services. This step-by-step guide simplifies setting up a git-based CMS for static site generators, perfect for those seeking an independent and streamlined content management system.', '2023-08-18', '
Hi everyone!
In this tutorial, I''ll show you how to host your own Decap CMS _(formerly known as Netlify-CMS)_ backend without the need for another external service.

[Decap CMS](https://github.com/decaporg/decap-cms) is a git based CMS for Static site generator like eleventy or hugo that''s simply to use and easy to deploy, but the problem is that you need to use Netlify to host the backend, and this is not good for some people, so I''m writing this article to show you how to host your own backend.

By the end of this article, you will be able to host Decap CMS and have a fully functional content management system that you can use to build your website or blog.

## Prerequisites

Before we begin, make sure you have the following:

- A GitHub account
- A server to host the Decap CMS
- nothing else!

## Step 1: Create OAuth Application

We will use GitHub as the OAuth provider for our Decap CMS backend, So to create an OAuth application, you will need to:

1. Go to the [Github OAuth settings](https://github.com/settings/applications/new) from `Settings > Developer Settings > OAuth Apps > Generate New`
2. In the Application name field, enter a name for your application.
3. In the Homepage URL field, enter the URL of your website.
4. In the Authorization callback URL field, enter the URL that will be redirected to after authentication. This URL will depend on your Decap CMS backend. In this post, we will set the callback URL to _**${siteURL}/callback**_.

Once you have entered all of the required information, click Create Application.

Something like this:

![Create Oauth app on Github for Decap CMS](/img/blog/self-hosting-decap-cms/create-oauth-screenshot.jpg)

Then when the application is created, save the `Client ID` and create new `Client secrets` for use in the last step, We will need these values to configure the Decap CMS backend.

![Create client ID and secret ID in Github OAuth app](/img/blog/self-hosting-decap-cms/oauth-setting-screenshot.jpg)

## Step 2: Add CMS to the Website

After creating the OAuth application, we need to add the Decap CMS to our website, first, you must install Decap-CMS in your typescript/javascript based project:

```sh
npm install netlify-cms-app

# yarn add netlify-cms-app
```

Then add admin html file and javascript/typescript file, in html required to add `noindex` meta tag to prevent search engine index admin panel, and in javascript file, we need to import `netlify-cms-app` and call `init` method to initialize the admin panel.

`admin.html`

```html
<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="robots" content="noindex" />
    <title>Website | Admin Panel</title>
  </head>
  <body>
    <script type="module" src="admin.js"></script>
  </body>
</html>
```

`admin.js`

```js
import CMS from ''netlify-cms-app'';

CMS.init();
```

> If you''re using Hugo, to add an admin panel to the `/admin` address, you can add `admin/_index.md` to the `content` folder and also `_default/admin.html` to `layouts`.

To speed up load time you can use a Javascript bundler to minify and treeshake the `netlify-cms-app` package, I''m use [@alwatr/nano-build](https://github.com/Alwatr/nanolib/tree/next/packages/nano-build) as a bundler, but you can use any bundler you want.

## Step 3: Setup Backend

Based Decap-CMS [documentation](https://decapcms.org/docs/external-oauth-clients/)
you can use an external OAuth client.
I''m testing [ublabs/netlify-cms-oauth](https://github.com/ublabs/netlify-cms-oauth) with vercel and this work correctly, but our goal was to run on our own servers, not on another PaaS! so I''m rewriting this to run with NodeJS with packages I was using! and publish them to [decap-cms-github-backend](https://github.com/njfamirm/decap-cms-github-backend), this repo also publishes a docker image of Decap CMS GitHub backend to `ghcr.io`, so we can use this to deploy own backend!

You can also customize the scope of the OAuth application in this custom backend by setting the `OAUTH_GITHUB_SCOPE` environment variable. See [Github Documentation](https://docs.github.com/en/apps/oauth-apps/building-oauth-apps/scopes-for-oauth-apps#available-scopes).

Now you can add a docker image into your deployment process with this envs:

```toml
CMS_BACKEND_IMAGE=''ghcr.io/njfamirm/decap-cms-github-backend:1.2.0''
OAUTH_GITHUB_CLIENT_ID=''maybe-secret''
OAUTH_GITHUB_CLIENT_SECRET=''secret''
DOMAIN=''decap-demo.njfamirm.ir''
OAUTH_GITHUB_SCOPE=''public_repo''

# Enable debug logging
# CMS_BACKEND_DEBUG=1
```

> **Note:** Always check the latest releases on the [GitHub repository](https://github.com/njfamirm/decap-cms-github-backend) for the most up-to-date version.

and docker compose like this:

```yaml
services:
  cms-backend:
    image: ${CMS_BACKEND_IMAGE}

    restart: unless-stopped

    environment:
      - OAUTH_GITHUB_CLIENT_SECRET=${OAUTH_GITHUB_CLIENT_SECRET}
      - OAUTH_GITHUB_CLIENT_ID=${OAUTH_GITHUB_CLIENT_ID}
      - ALWATR_DEBUG=${CMS_BACKEND_DEBUG-}
      - OAUTH_GITHUB_SCOPE=${OAUTH_GITHUB_SCOPE-}
```

## Step 4: Setup Admin config

Amazing, almost all thing is done, just need to add Decap-CMS into the admin `config.yml` file like this:

```yaml
backend:
  name: github
  branch: main
  repo: njfamirm/amazing-oauth
  base_url: https://auth.amazing-oauth.name/
```

Now when you deploy the backend, can login by going to the `https://amazing-oauth.name/admin` page and get access to the CMS to push commit, create and merge PR in your repo!

## Conclusion

In this tutorial, we have learned how to host our own Decap CMS backend without the need for another external service.

## Resources

- [Decap CMS](https://decapcms.org/)
- [decap-cms-github-backend](https://github.com/njfamirm/decap-cms-github-backend)
- [Authorizing OAuth apps](https://docs.github.com/en/apps/oauth-apps/building-oauth-apps/authorizing-oauth-apps)', 0, 'https://medium.com/@njfamirm/a-step-by-step-guide-to-self-hosting-decap-cms-5425ab44abca', '{"full":"/img/blog/self-hosting-decap-cms/cover-1600.webp","thumb":"/img/blog/self-hosting-decap-cms/cover-320.webp","og":"/img/blog/self-hosting-decap-cms/cover-og.jpg"}');
INSERT OR IGNORE INTO posts (slug, title, summary, date, content, draft, canonical, cover) VALUES ('strapi-custom-api', 'Creating a Searchable Reading List with Strapi CMS Custom API', 'Uncover the efficient way to create a searchable reading list using Strapi CMS in this tutorial. Ideal for programmers who want to efficiently manage and access their valuable learning resources, this guide simplifies the process, enhancing your programming lifestyle with organized and easily retrievable information.', '2023-09-19', '
Hi everyone!

As programmers, we are constantly learning and reading articles, blog posts, and documentation. Maybe this is the most important part of **programming lifestyle**!
Unfortunately, we do not keep those resource anywhere, and even if we keep them on our notes because it is not accessible through searching, we can''t access them anymore.

## Idea

An interesting solution for our problem is a **`searchable reading list`** that''s I got this idea from the <a href="https://esif.dev" target="_blank">esif.dev</a> blog.

At the end, you can setup and maintain a **`searchable-reading-list`** of valuable resources that you encounter during your programming journey!

## Roadmap

Since we may read several articles in a day and need to put it in the reading-list, We needed to have a CMS, so that I could put the links there very quickly and easily and not think about anything else.

Also, our reading list page should work with the API and not need to be built statically like other pages with <a href="https://www.11ty.dev/" target="_blank">Eleventy</a>. So I decided to use <a href="https://strapi.io/" target="_blank">Strapi</a> as a beautiful, dynamic, and easy-to-use CMS.

## Preparing the environment

Before we can start building our reading-list, we need to create a new Strapi project.

```bash
yarn create strapi-app reading-list --ts
```

## Create Content Type

First, we need to create a content-type that we can put our reading-list in, So to create a content type for our reading-list, we can use the Strapi CLI and run the following command in our project directory. This will generate a new content type with the specified name and fields.

This command will create a new content type called reading-list and generate the necessary files and fields to get started building our custom API.

```bash
yarn strapi generate
```

```txt
  ? Strapi Generators content-type - Generate a content type for an API
  ? Content type display name Reading List
  ? Content type singular name reading-list
  ? Content type plural name reading-lists
  ? Please choose the model type Collection Type
  ? Use draft and publish? No
  ? Do you want to add attributes? Yes
  ? Name of attribute title
  ? What type of attribute string
  ? Do you want to add another attribute? Yes
  ? Name of attribute url
  ? What type of attribute string
  ? Do you want to add another attribute? Yes
  ? Name of attribute keyword
  ? What type of attribute text
  ? Do you want to add another attribute? Yes
  ? Name of attribute description
  ? What type of attribute richtext
  ? Do you want to add another attribute? Yes
  ? Name of attribute keyword
  ? What type of attribute text
  ? Do you want to add another attribute? No
  ? Where do you want to add this model? Add model to new API
  ? Name of the new API? reading-list
  ? Bootstrap API related files? Yes
  ✔  ++ /api/reading-list/content-types/reading-list/schema.json
  ✔  +- /api/reading-list/content-types/reading-list/schema.json
  ✔  ++ /api/reading-list/controllers/reading-list.ts
  ✔  ++ /api/reading-list/services/reading-list.ts
  ✔  ++ /api/reading-list/routes/reading-list.ts
```

<details>
  <summary>
    This is a base schema, but we can improve them by adding regex and unique to the url field and also making the title and the url required, this is result of the schema can put under api/reading-list/content-types/reading-list/schema.json:
  </summary>

```json
{
  "kind": "collectionType",
  "collectionName": "reading_lists",
  "info": {
    "singularName": "reading-list",
    "pluralName": "reading-lists",
    "displayName": "Reading List",
    "description": ""
  },
  "options": {
    "draftAndPublish": false
  },
  "attributes": {
    "title": {
      "type": "string",
      "required": true
    },
    "url": {
      "type": "string",
      "regex": "https?:\\/\\/(www\\.)?[-a-zA-Z0-9@:%._\\+~#=]{1,256}\\.[a-zA-Z0-9()]{1,6}\\b([-a-zA-Z0-9()@:%_\\+.~#?&//=]*)",
      "required": true,
      "unique": true
    },
    "description": {
      "type": "richtext"
    },
    "keyword": {
      "type": "text",
      "required": false
    }
  }
}
```

</details>

![Screenshot of strapi content type](/img/blog/strapi-custom-api/content-type.jpg)

Very good, Now we have simple reading list in strapi, let''s make them searchable!

## Search Custom API

In this step we''ll use the strapi-generate command again to creates a custom API pure file structure.

```bash
yarn strapi generate
```

```txt
  ? Strapi Generators api - Generate a basic API
  ? API name reading-list-search
  ? Is this API for a plugin? No
  ✔  ++ /api/reading-list-search/routes/reading-list-search.ts
  ✔  ++ /api/reading-list-search/controllers/reading-list-search.ts
  ✔  ++ /api/reading-list-search/services/reading-list-search.ts
```

Now we need to fill the files with the correct codes.

## Service

Services are a set of reusable functions to simplify controllers'' logic. <sup> <a href="https://docs.strapi.io/dev-docs/backend-customization/services" target="_blank">ReadMore</a></sup>

In this step, we use the service to create a function to get the reading list and filter them. The keyword parameter is used to filter the reading-list based on their keywords, and if no keyword is given, it returns all content of reading-list.

`api/reading-list-search/services/reading-list-search.js`:

```ts
import {errors} from ''@strapi/utils'';

async function search(keyword?: string) {
  try {
    const entries = await strapi.entityService.findMany(''api::reading-list.reading-list'', {});

    let filteredEntries = entries;
    if (keyword) {
      filteredEntries = entries.filter((entry) => {
        const keywords = entry.keyword.split(''\n'').map((keyword) => keyword.trim());
        return keywords.includes(keyword);
      });
    }

    return filteredEntries;
  } catch (err) {
    throw new errors.ApplicationError(''Something went wrong'');
  }
}

export default {search};
```

this function first gets reading-list with [findMany](https://docs.strapi.io/dev-docs/api/entity-service/crud#findmany) and then filters them using the typescript filter function.

## Controller

Controllers contain a set of methods, called actions, reached by the client according to the requested route. <sup> <a href="https://docs.strapi.io/dev-docs/backend-customization/controllers" target="_blank">ReadMore</a></sup>

To write a controller for the reading-list search function, set the content of the `api/reading-list-search/controllers/reading-list-search.js` file something like this to pass keyword search query into search service function.

```ts
async function search(ctx) {
  try {
    return await strapi.service(''api::reading-list-search.reading-list-search'').search(ctx.request.query.keyword);
  } catch (err) {
    ctx.badRequest(''Reading list search controller error'', {detail: err});
  }
}

export default {search};
```

## Route

Requests sent to Strapi on any URL are handled by routes. <sup> <a href="https://docs.strapi.io/dev-docs/backend-customization/routes" target="_blank">ReadMore</a></sup>

We must add this endpoint and sets the previous controller as the route handler, put this code to `api/reading-list-search/routes/reading-list-search.ts`:

```ts
export default {
  routes: [
    {
      method: ''GET'',
      path: ''/reading-list-search'',
      handler: ''reading-list-search.search'',
      config: {
        policies: [],
      },
    },
  ],
};
```

Now this route is accessible at <a href="http://localhost:1337/api/reading-list-search" target="_blank">/api/reading-list-search</a>, of course if we do the next step 🤓!

## Set Permission

By default, this API can''t be accessible publicly so set the correct permission.

![Screenshot of set permission for strapi custom API](/img/blog/strapi-custom-api/api-permission.jpg)

## Result

Congratulations 🎉, we create a custom API for searching in our reading-list using Strapi CMS.

![Screenshot of reading list custom API response](/img/blog/strapi-custom-api/api-result.jpg)

I hope this article is useful for you, and it is a step towards a society where we grow together ♥️', 0, 'https://medium.com/@njfamirm/creating-a-searchable-reading-list-with-strapi-cms-custom-api-5907bb5150a8', '{"full":"/img/blog/strapi-custom-api/cover-1600.webp","thumb":"/img/blog/strapi-custom-api/cover-320.webp","og":"/img/blog/strapi-custom-api/cover-og.jpg"}');

INSERT OR IGNORE INTO tags (name, slug) VALUES ('11ty', '11ty');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Agents', 'agents');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('AI', 'ai');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Architecture', 'architecture');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Automation', 'automation');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('best-practice', 'best-practice');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('decap-cms', 'decap-cms');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('dependencies', 'dependencies');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Engineering', 'engineering');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('engineering-culture', 'engineering-culture');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('git', 'git');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('idea', 'idea');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('jamstack', 'jamstack');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('MCP', 'mcp');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('netlify-cms', 'netlify-cms');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Notes', 'notes');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('oauth', 'oauth');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Obsidian', 'obsidian');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('refactoring', 'refactoring');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('self-hosting', 'self-hosting');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('software-architecture', 'software-architecture');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('SSG', 'ssg');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('strapi', 'strapi');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('technical-debt', 'technical-debt');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Vendor Lock-in', 'vendor lock-in');
INSERT OR IGNORE INTO tags (name, slug) VALUES ('Workflow', 'workflow');

INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'ai-vs-human-brain', id FROM tags WHERE slug = 'ai';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'boss-long-running-agent', id FROM tags WHERE slug = 'ai';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'boss-long-running-agent', id FROM tags WHERE slug = 'agents';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'boss-long-running-agent', id FROM tags WHERE slug = 'workflow';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'dont-get-vendor-locked-in-ai-era', id FROM tags WHERE slug = 'ai';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'dont-get-vendor-locked-in-ai-era', id FROM tags WHERE slug = 'engineering';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'dont-get-vendor-locked-in-ai-era', id FROM tags WHERE slug = 'architecture';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'dont-get-vendor-locked-in-ai-era', id FROM tags WHERE slug = 'vendor lock-in';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'eleventy-folder-structure-guide', id FROM tags WHERE slug = '11ty';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'eleventy-folder-structure-guide', id FROM tags WHERE slug = 'jamstack';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'eleventy-folder-structure-guide', id FROM tags WHERE slug = 'ssg';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'eleventy-folder-structure-guide', id FROM tags WHERE slug = 'best-practice';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'git-separate', id FROM tags WHERE slug = 'git';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'learn-from-anthropic-project-vend', id FROM tags WHERE slug = 'ai';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'learn-from-anthropic-project-vend', id FROM tags WHERE slug = 'automation';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'lightweight-app-development-mcp-agent', id FROM tags WHERE slug = 'ai';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'lightweight-app-development-mcp-agent', id FROM tags WHERE slug = 'mcp';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'lightweight-app-development-mcp-agent', id FROM tags WHERE slug = 'agents';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'lightweight-app-development-mcp-agent', id FROM tags WHERE slug = 'automation';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'lorem-ipsum-ir-launched', id FROM tags WHERE slug = '11ty';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'lorem-ipsum-ir-launched', id FROM tags WHERE slug = 'jamstack';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'lorem-ipsum-ir-launched', id FROM tags WHERE slug = 'ssg';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'not-invented-here-audit', id FROM tags WHERE slug = 'software-architecture';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'not-invented-here-audit', id FROM tags WHERE slug = 'engineering-culture';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'not-invented-here-audit', id FROM tags WHERE slug = 'technical-debt';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'not-invented-here-audit', id FROM tags WHERE slug = 'dependencies';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'not-invented-here-audit', id FROM tags WHERE slug = 'refactoring';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'obsidian-mcp-brain-dump', id FROM tags WHERE slug = 'obsidian';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'obsidian-mcp-brain-dump', id FROM tags WHERE slug = 'mcp';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'obsidian-mcp-brain-dump', id FROM tags WHERE slug = 'notes';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'obsidian-mcp-brain-dump', id FROM tags WHERE slug = 'ai';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'self-hosting-decap-cms', id FROM tags WHERE slug = 'decap-cms';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'self-hosting-decap-cms', id FROM tags WHERE slug = 'netlify-cms';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'self-hosting-decap-cms', id FROM tags WHERE slug = 'self-hosting';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'self-hosting-decap-cms', id FROM tags WHERE slug = 'oauth';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'strapi-custom-api', id FROM tags WHERE slug = 'strapi';
INSERT OR IGNORE INTO post_tags (post_slug, tag_id) SELECT 'strapi-custom-api', id FROM tags WHERE slug = 'idea';
