/**
 * Bundles Markdown posts into a JSON module so server components can read
 * content on Cloudflare Workers, where the repo filesystem is not available.
 *
 * Runs as part of `prebuild` / `predev`; `lib/generated/` is gitignored.
 */
import fs from 'node:fs'
import path from 'node:path'
import matter from 'gray-matter'

const root = process.cwd()
const postsDir = path.join(root, 'content/blog')
const publicDir = path.join(root, 'public')
const outputFile = path.join(root, 'lib/generated/posts.json')

const coverExtensions = ['jpg', 'jpeg', 'png', 'webp', 'avif']

function publicFile(publicPath) {
  return fs.existsSync(path.join(publicDir, publicPath)) ? publicPath : undefined
}

function findCover(slug, fromMatter) {
  const source =
    fromMatter ??
    coverExtensions
      .map((ext) => publicFile(`/img/blog/${slug}/cover.${ext}`))
      .find(Boolean)

  if (!source) return undefined

  const derivative = (name) => publicFile(`/img/blog/${slug}/${name}`) ?? source

  return {
    full: derivative('cover-1600.webp'),
    thumb: derivative('cover-320.webp'),
    og: derivative('cover-og.jpg'),
  }
}

const posts = fs
  .readdirSync(postsDir)
  .filter((fileName) => fileName.endsWith('.md'))
  .sort()
  .map((fileName) => {
    const slug = fileName.replace(/\.md$/, '')
    const raw = fs.readFileSync(path.join(postsDir, fileName), 'utf8')
    const { data, content } = matter(raw)

    const post = {
      slug,
      title: data.title,
      summary: data.summary,
      date:
        data.date instanceof Date
          ? data.date.toISOString().split('T')[0]
          : String(data.date),
      tags: (data.tags || []).map(String),
      draft: data.draft === true,
      content,
    }

    if (data.canonical) post.canonical = String(data.canonical)
    const cover = findCover(slug, data.cover)
    if (cover) post.cover = cover

    return post
  })

fs.mkdirSync(path.dirname(outputFile), { recursive: true })
fs.writeFileSync(outputFile, `${JSON.stringify(posts, null, 2)}\n`, 'utf8')
