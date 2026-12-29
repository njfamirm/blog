# njfamirm blog

Personal blog built with Next.js (static export). Posts are Markdown files in `content/blog/`.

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
