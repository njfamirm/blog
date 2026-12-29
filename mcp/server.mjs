#!/usr/bin/env node
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import matter from 'gray-matter'
import { Server } from '@modelcontextprotocol/sdk/server/index.js'
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js'
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js'

const REPO_ROOT = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  '..'
)
const CONTENT_DIR = process.env.BLOG_CONTENT_DIR
  ? path.resolve(process.env.BLOG_CONTENT_DIR)
  : path.join(REPO_ROOT, 'content/blog')

const SLUG_RE = /^[a-z0-9]+(?:-[a-z0-9]+)*$/
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/

function fail(message) {
  throw new Error(message)
}

function assertSlug(slug) {
  if (typeof slug !== 'string' || slug.length > 120 || !SLUG_RE.test(slug)) {
    fail(
      'slug must be lowercase letters, numbers, and single hyphens (e.g. "my-post")'
    )
  }
  return slug
}

function resolvePostPath(slug) {
  assertSlug(slug)
  const file = path.resolve(CONTENT_DIR, `${slug}.md`)
  const rel = path.relative(CONTENT_DIR, file)
  if (!rel || rel.startsWith('..') || path.isAbsolute(rel) || rel.includes(path.sep)) {
    fail('slug escapes content/blog')
  }
  return file
}

function normalizeText(value, field, maxLength = 500) {
  if (typeof value !== 'string') fail(`${field} must be a string`)
  const trimmed = value.trim()
  if (!trimmed) fail(`${field} must not be empty`)
  if (trimmed.length > maxLength) {
    fail(`${field} must be at most ${maxLength} characters`)
  }
  return trimmed
}

function normalizeDate(value) {
  if (typeof value !== 'string' || !DATE_RE.test(value)) {
    fail('date must be in YYYY-MM-DD format')
  }
  const parsed = new Date(`${value}T00:00:00.000Z`)
  if (Number.isNaN(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== value) {
    fail('date is not a valid calendar date')
  }
  return value
}

function normalizeTags(value) {
  if (!Array.isArray(value) || value.length === 0) {
    fail('tags must be a non-empty array of strings')
  }
  if (value.length > 20) fail('tags must contain at most 20 items')

  const tags = []
  for (const tag of value) {
    if (typeof tag !== 'string') fail('each tag must be a string')
    const trimmed = tag.trim()
    if (!trimmed) fail('tags must not contain empty values')
    if (trimmed.length > 50) fail('each tag must be at most 50 characters')
    if (/[\u0000-\u001f\u007f]/.test(trimmed)) {
      fail('tags must not contain control characters')
    }
    if (!tags.includes(trimmed)) tags.push(trimmed)
  }
  return tags
}

function formatDate(value) {
  if (value instanceof Date) return value.toISOString().slice(0, 10)
  return value == null ? '' : String(value)
}

function readPostFile(file, slug) {
  const raw = fs.readFileSync(file, 'utf8')
  const { data, content } = matter(raw)
  const post = {
    slug,
    title: typeof data.title === 'string' ? data.title : '',
    summary: typeof data.summary === 'string' ? data.summary : '',
    date: formatDate(data.date),
    tags: Array.isArray(data.tags) ? data.tags.map(String) : [],
    draft: data.draft === true,
    content: content.trim(),
    file: path.relative(REPO_ROOT, file),
  }
  if (data.canonical) post.canonical = String(data.canonical)
  return post
}

function serializePost(post) {
  const data = {
    title: post.title,
    summary: post.summary,
    date: post.date,
    tags: post.tags,
  }
  if (post.draft) data.draft = true
  if (post.canonical) data.canonical = post.canonical
  return matter.stringify(`${post.content.trim()}\n`, data)
}

function writePostFile(file, post) {
  fs.mkdirSync(path.dirname(file), { recursive: true })
  fs.writeFileSync(file, serializePost(post), 'utf8')
}

function postMeta(post) {
  const { content: _content, ...meta } = post
  return meta
}

function getAllPosts() {
  if (!fs.existsSync(CONTENT_DIR)) return []
  return fs
    .readdirSync(CONTENT_DIR)
    .filter((name) => name.endsWith('.md'))
    .map((name) => {
      const slug = name.slice(0, -3)
      return readPostFile(path.join(CONTENT_DIR, name), slug)
    })
    .sort((a, b) => b.date.localeCompare(a.date) || a.slug.localeCompare(b.slug))
}

function filterPosts(posts, { tag, status = 'all' }) {
  if (!['all', 'published', 'draft'].includes(status)) {
    fail('status must be one of: all, published, draft')
  }
  const tagFilter = tag ? normalizeText(tag, 'tag', 50).toLowerCase() : undefined
  return posts.filter((post) => {
    if (status === 'published' && post.draft) return false
    if (status === 'draft' && !post.draft) return false
    if (tagFilter && !post.tags.some((t) => t.toLowerCase() === tagFilter)) {
      return false
    }
    return true
  })
}

function listPosts(args = {}) {
  return filterPosts(getAllPosts(), args).map(postMeta)
}

function getPost(args = {}) {
  const slug = assertSlug(args.slug)
  const file = resolvePostPath(slug)
  if (!fs.existsSync(file)) fail(`post not found: ${slug}`)
  return readPostFile(file, slug)
}

function searchPosts(args = {}) {
  const query = normalizeText(args.query, 'query', 200).toLowerCase()
  const limit =
    args.limit === undefined
      ? 20
      : Number.isInteger(args.limit) && args.limit >= 1 && args.limit <= 100
        ? args.limit
        : fail('limit must be an integer between 1 and 100')

  return filterPosts(getAllPosts(), args)
    .filter((post) => {
      const haystack = [
        post.title,
        post.summary,
        post.tags.join(' '),
        post.content,
      ]
        .join('\n')
        .toLowerCase()
      return haystack.includes(query)
    })
    .slice(0, limit)
    .map((post) => {
      const contentIndex = post.content.toLowerCase().indexOf(query)
      const snippet =
        contentIndex === -1
          ? post.summary.slice(0, 200)
          : post.content
              .slice(Math.max(0, contentIndex - 80), contentIndex + query.length + 120)
              .replace(/\s+/g, ' ')
              .trim()
      return {
        slug: post.slug,
        title: post.title,
        summary: post.summary,
        date: post.date,
        tags: post.tags,
        draft: post.draft,
        snippet,
      }
    })
}

function createPost(args = {}) {
  const slug = assertSlug(args.slug)
  const file = resolvePostPath(slug)
  if (fs.existsSync(file)) fail(`post already exists: ${slug}`)

  const draft = args.draft === undefined ? true : args.draft
  if (typeof draft !== 'boolean') fail('draft must be a boolean')
  const date =
    args.date === undefined
      ? new Date().toISOString().slice(0, 10)
      : normalizeDate(args.date)

  const post = {
    slug,
    title: normalizeText(args.title, 'title', 200),
    summary: normalizeText(args.summary, 'summary', 1000),
    date,
    tags: normalizeTags(args.tags),
    draft,
    content: normalizeText(args.content, 'content', 500_000),
  }
  if (args.canonical !== undefined) {
    post.canonical = normalizeText(args.canonical, 'canonical', 500)
  }

  writePostFile(file, post)
  return readPostFile(file, slug)
}

function updatePost(args = {}) {
  const slug = assertSlug(args.slug)
  const file = resolvePostPath(slug)
  if (!fs.existsSync(file)) fail(`post not found: ${slug}`)

  const fields = ['title', 'summary', 'date', 'tags', 'content', 'draft', 'canonical']
  if (!fields.some((field) => args[field] !== undefined)) {
    fail(`no fields to update; provide one of: ${fields.join(', ')}`)
  }

  const existing = readPostFile(file, slug)
  const updated = { ...existing }

  if (args.title !== undefined) {
    updated.title = normalizeText(args.title, 'title', 200)
  }
  if (args.summary !== undefined) {
    updated.summary = normalizeText(args.summary, 'summary', 1000)
  }
  if (args.date !== undefined) updated.date = normalizeDate(args.date)
  if (args.tags !== undefined) updated.tags = normalizeTags(args.tags)
  if (args.content !== undefined) {
    updated.content = normalizeText(args.content, 'content', 500_000)
  }
  if (args.draft !== undefined) {
    if (typeof args.draft !== 'boolean') fail('draft must be a boolean')
    updated.draft = args.draft
  }
  if (args.canonical !== undefined) {
    updated.canonical = normalizeText(args.canonical, 'canonical', 500)
  }

  writePostFile(file, updated)
  return readPostFile(file, slug)
}

function listTags() {
  const bySlug = new Map()
  for (const post of getAllPosts()) {
    for (const tag of post.tags) {
      const slug = tag.toLowerCase()
      const existing = bySlug.get(slug)
      if (existing) existing.count += 1
      else bySlug.set(slug, { slug, label: tag, count: 1 })
    }
  }
  return [...bySlug.values()].sort(
    (a, b) => b.count - a.count || a.slug.localeCompare(b.slug)
  )
}

const TOOLS = [
  {
    name: 'list_posts',
    description:
      'List blog posts from content/blog with metadata (newest first). Optionally filter by tag or published/draft status.',
    inputSchema: {
      type: 'object',
      properties: {
        tag: { type: 'string', description: 'Filter by tag (case-insensitive).' },
        status: {
          type: 'string',
          enum: ['all', 'published', 'draft'],
          description: 'Filter by status. Defaults to all.',
        },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'get_post',
    description: 'Read one blog post by slug, including frontmatter metadata and full Markdown content.',
    inputSchema: {
      type: 'object',
      properties: {
        slug: { type: 'string', description: 'Post slug (filename without .md).' },
      },
      required: ['slug'],
      additionalProperties: false,
    },
  },
  {
    name: 'search_posts',
    description:
      'Search blog posts by text across title, summary, tags, and content. Returns matching metadata and snippets.',
    inputSchema: {
      type: 'object',
      properties: {
        query: { type: 'string', description: 'Case-insensitive search text.' },
        tag: { type: 'string', description: 'Optional tag filter.' },
        status: {
          type: 'string',
          enum: ['all', 'published', 'draft'],
          description: 'Filter by status. Defaults to all.',
        },
        limit: {
          type: 'integer',
          minimum: 1,
          maximum: 100,
          description: 'Maximum results. Defaults to 20.',
        },
      },
      required: ['query'],
      additionalProperties: false,
    },
  },
  {
    name: 'create_post',
    description:
      'Create a new Markdown post in content/blog with validated frontmatter and content. Defaults to draft: true; pass draft: false to publish.',
    inputSchema: {
      type: 'object',
      properties: {
        slug: { type: 'string', description: 'Lowercase kebab-case slug.' },
        title: { type: 'string' },
        summary: { type: 'string' },
        date: { type: 'string', description: 'YYYY-MM-DD. Defaults to today (UTC).' },
        tags: { type: 'array', items: { type: 'string' }, minItems: 1 },
        content: { type: 'string', description: 'Markdown body.' },
        draft: { type: 'boolean', description: 'Defaults to true.' },
        canonical: { type: 'string', description: 'Optional canonical URL.' },
      },
      required: ['slug', 'title', 'summary', 'tags', 'content'],
      additionalProperties: false,
    },
  },
  {
    name: 'update_post',
    description:
      'Update fields of an existing post in content/blog. Only provided fields change. Set draft: false to publish.',
    inputSchema: {
      type: 'object',
      properties: {
        slug: { type: 'string' },
        title: { type: 'string' },
        summary: { type: 'string' },
        date: { type: 'string', description: 'YYYY-MM-DD.' },
        tags: { type: 'array', items: { type: 'string' }, minItems: 1 },
        content: { type: 'string', description: 'Replacement Markdown body.' },
        draft: { type: 'boolean' },
        canonical: { type: 'string' },
      },
      required: ['slug'],
      additionalProperties: false,
    },
  },
  {
    name: 'list_tags',
    description: 'List all blog tags with post counts, most used first.',
    inputSchema: {
      type: 'object',
      properties: {},
      additionalProperties: false,
    },
  },
]

const TOOL_HANDLERS = {
  list_posts: listPosts,
  get_post: getPost,
  search_posts: searchPosts,
  create_post: createPost,
  update_post: updatePost,
  list_tags: listTags,
}

const server = new Server(
  { name: 'blog', version: '1.0.0' },
  { capabilities: { tools: {} } }
)

server.setRequestHandler(ListToolsRequestSchema, async () => ({ tools: TOOLS }))

server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params
  const handler = TOOL_HANDLERS[name]
  if (!handler) {
    return {
      content: [{ type: 'text', text: `Error: unknown tool: ${name}` }],
      isError: true,
    }
  }
  try {
    const result = handler(args ?? {})
    return {
      content: [{ type: 'text', text: JSON.stringify(result, null, 2) }],
    }
  } catch (error) {
    return {
      content: [
        {
          type: 'text',
          text: `Error: ${error instanceof Error ? error.message : String(error)}`,
        },
      ],
      isError: true,
    }
  }
})

const transport = new StdioServerTransport()
await server.connect(transport)
