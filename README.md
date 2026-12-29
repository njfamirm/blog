# njfamirm blog

Personal blog built with Next.js (static export). Posts are Markdown files in `content/blog/`.

## MCP server

The repo ships a local stdio MCP server for managing blog content from an AI agent.

Tools (all paths confined to `content/blog/`):

- `list_posts` — list posts with metadata, optional `tag` / `status` filter
- `get_post` — read one post including Markdown body
- `search_posts` — full-text search across title, summary, tags, and content
- `create_post` — create a post with validated frontmatter (`draft: true` by default)
- `update_post` — update any subset of fields, including `draft: false` to publish
- `list_tags` — list tags with counts

Frontmatter is validated for `title`, `summary`, `date` (`YYYY-MM-DD`), `tags`, and `draft`. Slugs must be lowercase kebab-case and can never escape `content/blog/`.

### Connect

Run the server directly (stdio):

```sh
pnpm mcp
```

Add it to OpenCode (project `opencode.json` is included):

```sh
opencode mcp add blog -- pnpm mcp
```

Or in Claude Desktop / any MCP client config:

```json
{
  "mcpServers": {
    "blog": {
      "command": "node",
      "args": ["/absolute/path/to/blog/mcp/server.mjs"]
    }
  }
}
```

### Verify

```sh
pnpm verify:mcp
```

This starts the real server over stdio, runs `initialize`, `tools/list`, and exercises all tools against a temporary copy of `content/blog` — it never modifies real posts.

## Deploy

`.github/workflows/deploy.yml` deploys the static site to Cloudflare Pages on every push to `main` and on manual `workflow_dispatch`:

1. Installs dependencies with `pnpm install --frozen-lockfile`
2. Runs `pnpm build` (includes the `prebuild` cover image optimization)
3. Deploys `out/` with `cloudflare/wrangler-action@v3` (`wrangler pages deploy out`)

Cloudflare Pages project: `njfamirm-ws` (configurable via `CLOUDFLARE_PAGES_PROJECT` in the workflow).

Required GitHub Actions secrets (set in the `njfamirm/blog` repository):

- `CLOUDFLARE_API_TOKEN` — API token with Cloudflare Pages edit permission
- `CLOUDFLARE_ACCOUNT_ID` — Cloudflare account ID

Set or update them with the GitHub CLI:

```sh
gh secret set CLOUDFLARE_API_TOKEN -R njfamirm/blog
gh secret set CLOUDFLARE_ACCOUNT_ID -R njfamirm/blog
```

To deploy manually from a local machine (requires `CLOUDFLARE_API_TOKEN` and optionally `CLOUDFLARE_ACCOUNT_ID` in the environment):

```sh
pnpm deploy
```
