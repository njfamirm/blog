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
