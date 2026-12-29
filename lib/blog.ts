import { remark } from 'remark'
import remarkGfm from 'remark-gfm'
import remarkRehype from 'remark-rehype'
import rehypeSlug from 'rehype-slug'
import rehypeHighlight from 'rehype-highlight'
import rehypeStringify from 'rehype-stringify'
import generatedPosts from './generated/posts.json'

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

interface StoredPost extends PostMeta {
  content: string
}

const posts = generatedPosts as StoredPost[]

export function getAllPostSlugs(): string[] {
  return posts.map((post) => post.slug)
}

function toMeta(post: StoredPost): PostMeta {
  const { content: _content, ...meta } = post
  return meta
}

/** Newest first. */
export function getSortedPostsData(): PostMeta[] {
  return posts
    .filter((post) => !post.draft)
    .map(toMeta)
    .sort((a, b) => (a.date < b.date ? 1 : a.date > b.date ? -1 : 0))
}

/**
 * Chronological number of each post, oldest = 1. Stable as new posts land,
 * which is why it counts up from the oldest rather than down from the newest.
 */
export function getPostNumbers(): Map<string, number> {
  const sorted = getSortedPostsData()
  return new Map(sorted.map((post, i) => [post.slug, sorted.length - i]))
}

export interface TagInfo {
  slug: string
  label: string
  count: number
}

/** Every tag, most used first, then alphabetical. */
export function getAllTags(): TagInfo[] {
  const byslug = new Map<string, { label: string; count: number }>()

  for (const post of getSortedPostsData()) {
    for (const tag of post.tags) {
      const slug = tagSlug(tag)
      const existing = byslug.get(slug)
      if (existing) existing.count += 1
      else byslug.set(slug, { label: tag, count: 1 })
    }
  }

  return [...byslug.entries()]
    .map(([slug, { label, count }]) => ({ slug, label, count }))
    .sort((a, b) => b.count - a.count || a.slug.localeCompare(b.slug))
}

export function getPostsByTag(slug: string): PostMeta[] {
  return getSortedPostsData().filter((post) =>
    post.tags.some((tag) => tagSlug(tag) === slug)
  )
}

/** Neighbours in reverse-chronological order. */
export function getAdjacentPosts(slug: string) {
  const sorted = getSortedPostsData()
  const i = sorted.findIndex((post) => post.slug === slug)
  if (i === -1) return { newer: undefined, older: undefined }
  return { newer: sorted[i - 1], older: sorted[i + 1] }
}

export async function getPostData(slug: string): Promise<Post> {
  const stored = posts.find((post) => post.slug === slug)
  if (!stored) throw new Error(`Post not found: ${slug}`)

  const processedContent = await remark()
    .use(remarkGfm)
    .use(remarkRehype)
    .use(rehypeSlug)
    .use(rehypeHighlight)
    .use(rehypeStringify)
    .process(stored.content)

  return { ...toMeta(stored), contentHtml: processedContent.toString() }
}
