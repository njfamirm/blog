# njfamirm blog

Personal blog built with Next.js 16 (App Router, SSR) and deployed to Cloudflare Workers via [OpenNext for Cloudflare](https://opennext.js.org/cloudflare). Posts are Markdown files in `content/blog/`.

## Content pipeline

Cloudflare Workers has no repo filesystem at runtime, so `scripts/generate-content.mjs` bundles `content/blog/*.md` and cover metadata into `lib/generated/posts.json` before Next builds. It runs automatically via `prebuild` and `predev` (both generated files are gitignored).

## Local development

```sh
pnpm install
pnpm dev        # Next.js dev server on http://localhost:3000
pnpm build      # next build (runs prebuild: covers + content bundle)
pnpm cf:build   # OpenNext Cloudflare build (outputs .open-next/)
pnpm preview    # cf:build + wrangler dev preview on http://localhost:8787
```

To deploy manually (requires `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` in the environment):

```sh
pnpm deploy     # opennextjs-cloudflare build + deploy
```

## Deploy via GitHub Actions

`.github/workflows/deploy.yml` builds and deploys the SSR Worker to Cloudflare on every push to `main` and on manual `workflow_dispatch`:

1. `pnpm install --frozen-lockfile`
2. `pnpm cf:build` (`opennextjs-cloudflare build`, includes cover optimization and content bundling)
3. `pnpm exec wrangler deploy` using `wrangler.jsonc` (Worker `njfamirm-blog`)

Required GitHub Actions secrets (set in the `njfamirm/blog` repository):

- `CLOUDFLARE_API_TOKEN` — Cloudflare API token with Workers Scripts edit permission for the account
- `CLOUDFLARE_ACCOUNT_ID` — Cloudflare account ID

Set or update them with the GitHub CLI:

```sh
gh secret set CLOUDFLARE_API_TOKEN -R njfamirm/blog
gh secret set CLOUDFLARE_ACCOUNT_ID -R njfamirm/blog
```

One-time Cloudflare setup: the first deploy creates/updates the `njfamirm-blog` Worker. Attach `www.njfamirm.ir` to the Worker under **Workers & Pages → njfamirm-blog → Settings → Domains & Routes**, verify it, then disable/delete the old `njfamirm-ws` Pages project. No Cloudflare Workers Builds dashboard setup is needed.

For future D1/MCP/admin routes, add bindings to `wrangler.jsonc` and configure any runtime secrets in the Worker's dashboard settings.
