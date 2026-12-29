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

## Deploy on Cloudflare Workers Builds (no GitHub Actions)

Deployment is done by Cloudflare directly from the GitHub repo, triggered on every push to `main`. `.github/workflows/deploy.yml` has been removed on purpose.

One-time setup in the Cloudflare dashboard:

1. Go to **Workers & Pages → Create → Workers → Connect to Git**, select `njfamirm/blog`, production branch `main`, root directory `/`.
2. Set the build command to `pnpm cf:build`.
3. Set the deploy command to `pnpm exec opennextjs-cloudflare deploy` (or `pnpm exec wrangler deploy`).
4. Save and deploy. The Worker name comes from `wrangler.jsonc` (`njfamirm-blog`).
5. Attach the custom domain (`www.njfamirm.ir`) to the Worker under **Settings → Domains & Routes**. Keep the old Cloudflare Pages project (`njfamirm-ws`) until the Worker serves the domain, then delete/disable it if desired.

No repository secrets or GitHub Actions are needed for this path. For future D1/MCP/admin routes, add bindings to `wrangler.jsonc` and configure any runtime secrets in the Worker's dashboard settings.
