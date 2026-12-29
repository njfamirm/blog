import { getCloudflareContext } from '@opennextjs/cloudflare'
import { remark } from 'remark'
import remarkGfm from 'remark-gfm'
import remarkRehype from 'remark-rehype'
import rehypeSlug from 'rehype-slug'
import rehypeHighlight from 'rehype-highlight'
import rehypeStringify from 'rehype-stringify'

export interface PostMeta {
  slug: string
  title: string
  summary: string
  date: string
  tags: string[]
  canonical?: string
  draft?: boolean
  cover?: PostCover
}

export interface Post extends PostMeta {
  contentHtml: string
}

/** URL form of a tag. Display casing varies ("AI", "LLM"), links must not. */
export function tagSlug(tag: string) {
  return tag.toLowerCase()
}

export interface PostCover {
  /** In-article, 1600px wide. */
  full: string
  /** Post list, 320px wide. */
  thumb: string
  /** Social cards, 1200px wide JPEG — webp still isn't safe for every crawler. */
  og: string
}

interface D1PreparedStatement {
  bind(...values: unknown[]): D1PreparedStatement
  all<T = Record<string, unknown>>(): Promise<{ results?: T[] }>
  first<T = Record<string, unknown>>(): Promise<T | null>
}

interface D1Database {
  prepare(query: string): D1PreparedStatement
}

interface PostRow {
  slug: string
  title: string
  summary: string
  date: string
  content?: string
  draft: number
  canonical: string | null
  cover: string | null
}

interface PostTagRow {
  post_slug: string
  name: string
}

interface TagCountRow {
  slug: string
  label: string
  count: number
}

function getDb(): D1Database {
  const { env } = getCloudflareContext()
  const db = (env as unknown as { DB?: D1Database }).DB
  if (!db) throw new Error('D1 binding "DB" is not configured')
  return db
}

function parseCover(value: string | null): PostCover | undefined {
  if (!value) return undefined
  try {
    const parsed = JSON.parse(value) as Partial<PostCover>
    if (parsed.full && parsed.thumb && parsed.og) {
      return { full: parsed.full, thumb: parsed.thumb, og: parsed.og }
    }
  } catch {
    // Ignore malformed optional cover metadata.
  }
  return undefined
}

function toMeta(row: PostRow, tags: string[]): PostMeta {
  const meta: PostMeta = {
    slug: row.slug,
    title: row.title,
    summary: row.summary,
    date: row.date,
    tags,
    draft: row.draft === 1,
  }
  if (row.canonical) meta.canonical = row.canonical
  const cover = parseCover(row.cover)
  if (cover) meta.cover = cover
  return meta
}

async function getTagsByPost(): Promise<Map<string, string[]>> {
  const db = getDb()
  const { results = [] } = await db
    .prepare(
      `SELECT pt.post_slug, t.name
       FROM post_tags pt
       JOIN tags t ON t.id = pt.tag_id
       ORDER BY t.name COLLATE NOCASE`
    )
    .all<PostTagRow>()

  const bySlug = new Map<string, string[]>()
  for (const row of results) {
    const tags = bySlug.get(row.post_slug) ?? []
    tags.push(row.name)
    bySlug.set(row.post_slug, tags)
  }
  return bySlug
}

export async function getAllPostSlugs(): Promise<string[]> {
  const db = getDb()
  const { results = [] } = await db
    .prepare('SELECT slug FROM posts WHERE draft = 0 ORDER BY date DESC, slug ASC')
    .all<{ slug: string }>()
  return results.map((row) => row.slug)
}

/** Newest first. */
export async function getSortedPostsData(): Promise<PostMeta[]> {
  const db = getDb()
  const [{ results = [] }, tagsByPost] = await Promise.all([
    db
      .prepare(
        `SELECT slug, title, summary, date, draft, canonical, cover
         FROM posts
         WHERE draft = 0
         ORDER BY date DESC, slug ASC`
      )
      .all<PostRow>(),
    getTagsByPost(),
  ])

  return results.map((row) => toMeta(row, tagsByPost.get(row.slug) ?? []))
}

/**
 * Chronological number of each post, oldest = 1. Stable as new posts land,
 * which is why it counts up from the oldest rather than down from the newest.
 */
export async function getPostNumbers(): Promise<Map<string, number>> {
  const sorted = await getSortedPostsData()
  return new Map(sorted.map((post, i) => [post.slug, sorted.length - i]))
}

export interface TagInfo {
  slug: string
  label: string
  count: number
}

/** Every tag, most used first, then alphabetical. */
export async function getAllTags(): Promise<TagInfo[]> {
  const db = getDb()
  const { results = [] } = await db
    .prepare(
      `SELECT t.slug AS slug, t.name AS label, COUNT(DISTINCT p.slug) AS count
       FROM tags t
       JOIN post_tags pt ON pt.tag_id = t.id
       JOIN posts p ON p.slug = pt.post_slug
       WHERE p.draft = 0
       GROUP BY t.id, t.slug, t.name
       ORDER BY count DESC, t.slug ASC`
    )
    .all<TagCountRow>()

  return results.map((row) => ({
    slug: row.slug,
    label: row.label,
    count: Number(row.count),
  }))
}

export async function getPostsByTag(slug: string): Promise<PostMeta[]> {
  const posts = await getSortedPostsData()
  return posts.filter((post) => post.tags.some((tag) => tagSlug(tag) === slug))
}

/** Neighbours in reverse-chronological order. */
export async function getAdjacentPosts(slug: string) {
  const sorted = await getSortedPostsData()
  const i = sorted.findIndex((post) => post.slug === slug)
  if (i === -1) return { newer: undefined, older: undefined }
  return { newer: sorted[i - 1], older: sorted[i + 1] }
}

export async function getPostData(slug: string): Promise<Post | null> {
  const db = getDb()
  const [row, tags] = await Promise.all([
    db
      .prepare(
        `SELECT slug, title, summary, date, content, draft, canonical, cover
         FROM posts
         WHERE slug = ? AND draft = 0`
      )
      .bind(slug)
      .first<PostRow>(),
    db
      .prepare(
        `SELECT t.name
         FROM post_tags pt
         JOIN tags t ON t.id = pt.tag_id
         WHERE pt.post_slug = ?
         ORDER BY t.name COLLATE NOCASE`
      )
      .bind(slug)
      .all<{ name: string }>(),
  ])

  if (!row) return null

  const processedContent = await remark()
    .use(remarkGfm)
    .use(remarkRehype)
    .use(rehypeSlug)
    .use(rehypeHighlight)
    .use(rehypeStringify)
    .process(row.content ?? '')

  return {
    ...toMeta(row, (tags.results ?? []).map((tag) => tag.name)),
    contentHtml: processedContent.toString(),
  }
}
