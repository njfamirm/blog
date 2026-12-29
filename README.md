# njfamirm blog

Personal blog built with Next.js 16 (App Router, SSR) and deployed as a **single Cloudflare Worker** (`njfamirm-blog`) with D1 database `njfamirm-blog-db`. Everything is served from the main domain (`njfamirm.ir` and `www.njfamirm.ir`):

- `/*` → SSR blog pages (OpenNext for Cloudflare)
- `/admin` (and `/admin/*`) → admin panel
- `/api` and `/api/*` → JSON API
- `/mcp` and `/mcp/*` → remote MCP server
- `njfamirm-blog-db` → D1 database (`posts`, `tags`, `post_tags`)

The single Worker is attached to the `njfamirm.ir` zone with Workers Routes in `wrangler.jsonc` (`njfamirm.ir/*` and `www.njfamirm.ir/*`).

Live URLs:

- Site: https://www.njfamirm.ir/ (also https://njfamirm.ir/)
- Admin: https://www.njfamirm.ir/admin (also https://njfamirm.ir/admin)
- MCP: https://www.njfamirm.ir/mcp (also https://njfamirm.ir/mcp)

## Local development

```sh
pnpm install
pnpm db:migrate:local   # create local D1 tables + seed current posts
pnpm dev                # Next.js dev server on http://localhost:3000
pnpm cf:build           # OpenNext Cloudflare build (outputs .open-next/)
pnpm preview            # cf:build + Wrangler preview on http://localhost:8787
```

For local admin/MCP requests, add a gitignored `.dev.vars` file with `ADMIN_TOKEN=<token>` (used by OpenNext in dev/preview).

## Content & database

- Schema and seed live in `migrations/0001_schema.sql` and `migrations/0002_seed.sql` (the seed imports the original `content/blog/*.md` posts; after that, D1 is the source of truth for the site and admin).
- New posts are created/edited in the admin panel or via MCP/API; the SSR site reads D1 on every request, so changes are visible immediately without a deploy.
- `content/blog/*.md` remains as the original seed source/archive.

## Admin panel & API

Open `/admin` on the main domain and sign in with the `ADMIN_TOKEN` secret (stored locally at `~/.config/njfamirm-blog/admin-token` and in GitHub secret `CMS_ADMIN_TOKEN`; synced to the Worker with `wrangler secret put ADMIN_TOKEN`).

The admin UI uses relative same-origin paths and supports listing, creating, editing, publishing/unpublishing, and deleting posts. API endpoints (all require `Authorization: Bearer <ADMIN_TOKEN>`):

- `GET/POST /api/posts`
- `GET/PUT/PATCH/DELETE /api/posts/:slug`
- `GET /api/tags`

## MCP

Remote MCP is served at `/mcp` on the main domain with Bearer token auth (same `ADMIN_TOKEN`). Tools: `list_posts`, `get_post`, `search_posts`, `create_post`, `update_post`, `list_tags`.

OpenCode (`opencode.json`):

```json
{
  "mcp": {
    "blog": {
      "type": "remote",
      "url": "https://www.njfamirm.ir/mcp",
      "headers": { "Authorization": "Bearer <ADMIN_TOKEN>" },
      "enabled": true
    }
  }
}
```

Claude Desktop / generic MCP client:

```json
{
  "mcpServers": {
    "blog": {
      "type": "http",
      "url": "https://www.njfamirm.ir/mcp",
      "headers": { "Authorization": "Bearer <ADMIN_TOKEN>" }
    }
  }
}
```

CLI-style example:

```sh
opencode mcp add blog --url https://www.njfamirm.ir/mcp \
  --header "Authorization: Bearer <ADMIN_TOKEN>"
```

## Deploy via GitHub Actions

`.github/workflows/deploy.yml` runs on push to `main` and `workflow_dispatch`:

1. `pnpm install --frozen-lockfile`
2. `pnpm exec wrangler d1 migrations apply njfamirm-blog-db --remote`
3. `pnpm cf:build`
4. `pnpm exec wrangler deploy` (single blog Worker + `njfamirm.ir/*` routes)
5. Syncs `ADMIN_TOKEN` from GitHub secret `CMS_ADMIN_TOKEN`

Required GitHub Actions secrets:

- `CLOUDFLARE_API_TOKEN` — needs Workers Scripts edit and Workers Routes edit; D1 edit is needed for the migration step (currently non-blocking so deploys still run if the token lacks D1 edit)
- `CLOUDFLARE_ACCOUNT_ID`
- `CMS_ADMIN_TOKEN` — admin/MCP bearer token (same value as Worker secret `ADMIN_TOKEN`)
