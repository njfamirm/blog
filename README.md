# njfamirm blog

Personal blog built with Next.js 16 (App Router, SSR) on Cloudflare Workers, with content stored in Cloudflare D1. There are two Workers sharing one D1 database:

- `njfamirm-blog` — public website (OpenNext for Cloudflare, SSR)
- `njfamirm-blog-cms` — admin panel + JSON API + remote MCP server
- `njfamirm-blog-db` — D1 database (`posts`, `tags`, `post_tags`)

Live URLs (workers.dev):

- Site: https://njfamirm-blog.njfamirm.workers.dev
- Admin: https://njfamirm-blog-cms.njfamirm.workers.dev/admin
- MCP: https://njfamirm-blog-cms.njfamirm.workers.dev/mcp

## Local development

```sh
pnpm install
pnpm db:migrate:local   # create local D1 tables + seed current posts
pnpm dev                # Next.js dev server on http://localhost:3000
pnpm cf:build           # OpenNext Cloudflare build (outputs .open-next/)
pnpm preview            # cf:build + Wrangler preview on http://localhost:8787
pnpm cms:dev            # CMS Worker + admin/MCP at http://localhost:8788
```

The CMS Worker needs a local admin token in `cms/.dev.vars`:

```sh
printf 'ADMIN_TOKEN=%s\n' "<token>" > cms/.dev.vars
```

## Content & database

- Schema and seed live in `migrations/0001_schema.sql` and `migrations/0002_seed.sql` (the seed imports the original `content/blog/*.md` posts; after that, D1 is the source of truth for the site and admin).
- New posts are created/edited in the admin panel or via MCP/API; the SSR site reads D1 on every request, so changes are visible immediately without a deploy.
- `content/blog/*.md` remains as the original seed source/archive.

## Admin panel & API

Open `/admin` on the CMS Worker and sign in with the `ADMIN_TOKEN` secret (stored locally at `~/.config/njfamirm-blog/admin-token` and in GitHub secret `CMS_ADMIN_TOKEN`; set on the Worker with `wrangler secret put ADMIN_TOKEN --config cms/wrangler.jsonc`).

The admin UI supports listing, creating, editing, publishing/unpublishing, and deleting posts. API endpoints (all require `Authorization: Bearer <ADMIN_TOKEN>`):

- `GET/POST /api/posts`
- `GET/PUT/PATCH/DELETE /api/posts/:slug`
- `GET /api/tags`
- `GET /health` (public)

## MCP

Remote MCP is served at `/mcp` on the CMS Worker with Bearer token auth (same `ADMIN_TOKEN`). Tools: `list_posts`, `get_post`, `search_posts`, `create_post`, `update_post`, `list_tags`.

OpenCode (`opencode.json`):

```json
{
  "mcp": {
    "blog": {
      "type": "remote",
      "url": "https://njfamirm-blog-cms.njfamirm.workers.dev/mcp",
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
      "url": "https://njfamirm-blog-cms.njfamirm.workers.dev/mcp",
      "headers": { "Authorization": "Bearer <ADMIN_TOKEN>" }
    }
  }
}
```

CLI-style example:

```sh
opencode mcp add blog --url https://njfamirm-blog-cms.njfamirm.workers.dev/mcp \
  --header "Authorization: Bearer <ADMIN_TOKEN>"
```

## Deploy via GitHub Actions

`.github/workflows/deploy.yml` runs on push to `main` and `workflow_dispatch`:

1. `pnpm install --frozen-lockfile`
2. `pnpm exec wrangler d1 migrations apply njfamirm-blog-db --remote`
3. `pnpm cf:build`
4. `pnpm exec wrangler deploy` (blog Worker)
5. `pnpm exec wrangler deploy --config cms/wrangler.jsonc` (CMS Worker)
6. Syncs `ADMIN_TOKEN` from GitHub secret `CMS_ADMIN_TOKEN`

Required GitHub Actions secrets:

- `CLOUDFLARE_API_TOKEN` — needs Workers Scripts edit + D1 edit permissions
- `CLOUDFLARE_ACCOUNT_ID`
- `CMS_ADMIN_TOKEN` — admin/MCP bearer token (same value as Worker secret `ADMIN_TOKEN`)

One-time Cloudflare setup still done manually: attach custom domains (`www.njfamirm.ir` for `njfamirm-blog`, optionally `cms.njfamirm.ir` for `njfamirm-blog-cms`) under **Workers & Pages → Worker → Settings → Domains & Routes**.
