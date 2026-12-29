import { env as workerEnv } from 'cloudflare:workers'
import { McpServer } from '@modelcontextprotocol/server'
import { createMcpHandler } from 'agents/mcp/server'
import { z } from 'zod'
import adminHtml from './admin.html'

const SLUG_RE = /^[a-z0-9]+(?:-[a-z0-9]+)*$/
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/

class HttpError extends Error {
  constructor(status, message) {
    super(message)
    this.status = status
  }
}

function fail(status, message) {
  throw new HttpError(status, message)
}

function assertSlug(slug) {
  if (typeof slug !== 'string' || slug.length > 120 || !SLUG_RE.test(slug)) {
    fail(400, 'slug must be lowercase letters, numbers, and single hyphens')
  }
  return slug
}

function normalizeText(value, field, maxLength = 500) {
  if (typeof value !== 'string') fail(400, `${field} must be a string`)
  const trimmed = value.trim()
  if (!trimmed) fail(400, `${field} must not be empty`)
  if (trimmed.length > maxLength) {
    fail(400, `${field} must be at most ${maxLength} characters`)
  }
  return trimmed
}

function normalizeDate(value) {
  if (typeof value !== 'string' || !DATE_RE.test(value)) {
    fail(400, 'date must be in YYYY-MM-DD format')
  }
  const parsed = new Date(`${value}T00:00:00.000Z`)
  if (Number.isNaN(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== value) {
    fail(400, 'date is not a valid calendar date')
  }
  return value
}

function normalizeTags(value) {
  if (!Array.isArray(value) || value.length === 0) {
    fail(400, 'tags must be a non-empty array of strings')
  }
  if (value.length > 20) fail(400, 'tags must contain at most 20 items')
  const tags = []
  const seen = new Set()
  for (const tag of value) {
    if (typeof tag !== 'string') fail(400, 'each tag must be a string')
    const trimmed = tag.trim()
    if (!trimmed) fail(400, 'tags must not contain empty values')
    if (trimmed.length > 50) fail(400, 'each tag must be at most 50 characters')
    if (/[\u0000-\u001f\u007f]/.test(trimmed)) {
      fail(400, 'tags must not contain control characters')
    }
    const key = trimmed.toLowerCase()
    if (!seen.has(key)) {
      seen.add(key)
      tags.push(trimmed)
    }
  }
  return tags
}

function normalizeDraft(value) {
  if (typeof value !== 'boolean') fail(400, 'draft must be a boolean')
  return value
}

function normalizeCanonical(value) {
  if (value === null) return null
  return normalizeText(value, 'canonical', 500)
}

function normalizeCover(value) {
  if (value === null) return null
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    fail(400, 'cover must be an object with full, thumb, and og strings, or null')
  }
  return {
    full: normalizeText(value.full, 'cover.full', 500),
    thumb: normalizeText(value.thumb, 'cover.thumb', 500),
    og: normalizeText(value.og, 'cover.og', 500),
  }
}

function parseCover(value) {
  if (!value) return null
  try {
    const parsed = JSON.parse(value)
    if (parsed && parsed.full && parsed.thumb && parsed.og) return parsed
  } catch {
    // Ignore malformed optional cover metadata.
  }
  return null
}

function toPost(row, tags) {
  return {
    slug: row.slug,
    title: row.title,
    summary: row.summary,
    date: row.date,
    tags,
    draft: row.draft === 1,
    canonical: row.canonical ?? null,
    cover: parseCover(row.cover),
    ...(row.content !== undefined ? { content: row.content } : {}),
  }
}

async function getTagsMap(db) {
  const { results = [] } = await db
    .prepare(
      `SELECT pt.post_slug, t.name
       FROM post_tags pt
       JOIN tags t ON t.id = pt.tag_id
       ORDER BY t.name COLLATE NOCASE`
    )
    .all()
  const map = new Map()
  for (const row of results) {
    const tags = map.get(row.post_slug) ?? []
    tags.push(row.name)
    map.set(row.post_slug, tags)
  }
  return map
}

async function getTagsForPost(db, slug) {
  const { results = [] } = await db
    .prepare(
      `SELECT t.name
       FROM post_tags pt
       JOIN tags t ON t.id = pt.tag_id
       WHERE pt.post_slug = ?
       ORDER BY t.name COLLATE NOCASE`
    )
    .bind(slug)
    .all()
  return results.map((row) => row.name)
}

async function getPost(db, slug) {
  assertSlug(slug)
  const row = await db
    .prepare(
      `SELECT slug, title, summary, date, content, draft, canonical, cover
       FROM posts WHERE slug = ?`
    )
    .bind(slug)
    .first()
  if (!row) return null
  const tags = await getTagsForPost(db, slug)
  return toPost(row, tags)
}

async function listPosts(db, args = {}) {
  const status = args.status ?? 'all'
  if (!['all', 'published', 'draft'].includes(status)) {
    fail(400, 'status must be one of: all, published, draft')
  }
  const params = []
  const joins = []
  const where = []
  if (args.tag) {
    const tag = normalizeText(args.tag, 'tag', 50).toLowerCase()
    joins.push('JOIN post_tags pt ON pt.post_slug = p.slug')
    joins.push('JOIN tags t ON t.id = pt.tag_id')
    where.push('t.slug = ?')
    params.push(tag)
  }
  if (status === 'published') where.push('p.draft = 0')
  if (status === 'draft') where.push('p.draft = 1')
  const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''

  const sql = `SELECT DISTINCT p.slug, p.title, p.summary, p.date, p.draft, p.canonical, p.cover
    FROM posts p ${joins.join(' ')} ${whereSql}
    ORDER BY p.date DESC, p.slug ASC`
  const { results = [] } = await db.prepare(sql).bind(...params).all()
  const tagsMap = await getTagsMap(db)
  return results.map((row) => toPost(row, tagsMap.get(row.slug) ?? []))
}

async function searchPosts(db, args = {}) {
  const query = normalizeText(args.query, 'query', 200).toLowerCase()
  const limit = args.limit === undefined ? 20 : args.limit
  if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
    fail(400, 'limit must be an integer between 1 and 100')
  }
  const status = args.status ?? 'all'
  if (!['all', 'published', 'draft'].includes(status)) {
    fail(400, 'status must be one of: all, published, draft')
  }
  const params = []
  const where = []
  if (status === 'published') where.push('draft = 0')
  if (status === 'draft') where.push('draft = 1')
  const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : ''
  const { results = [] } = await db
    .prepare(
      `SELECT slug, title, summary, date, content, draft, canonical, cover
       FROM posts ${whereSql} ORDER BY date DESC, slug ASC`
    )
    .bind(...params)
    .all()
  const tagsMap = await getTagsMap(db)
  const tagFilter = args.tag ? normalizeText(args.tag, 'tag', 50).toLowerCase() : null

  return results
    .map((row) => ({ row, tags: tagsMap.get(row.slug) ?? [] }))
    .filter(({ row, tags }) => {
      if (tagFilter && !tags.some((tag) => tag.toLowerCase() === tagFilter)) return false
      const haystack = [row.title, row.summary, tags.join(' '), row.content || '']
        .join('\n')
        .toLowerCase()
      return haystack.includes(query)
    })
    .slice(0, limit)
    .map(({ row, tags }) => {
      const content = row.content || ''
      const index = content.toLowerCase().indexOf(query)
      const snippet =
        index === -1
          ? row.summary.slice(0, 200)
          : content
              .slice(Math.max(0, index - 80), index + query.length + 120)
              .replace(/\s+/g, ' ')
              .trim()
      return { ...toPost(row, tags), snippet }
    })
}

async function listTags(db) {
  const { results = [] } = await db
    .prepare(
      `SELECT t.slug AS slug, t.name AS label, COUNT(DISTINCT pt.post_slug) AS count
       FROM tags t
       JOIN post_tags pt ON pt.tag_id = t.id
       GROUP BY t.id, t.slug, t.name
       ORDER BY count DESC, t.slug ASC`
    )
    .all()
  return results.map((row) => ({ slug: row.slug, label: row.label, count: Number(row.count) }))
}

function tagStatements(db, slug, tags) {
  const statements = tags.map((tag) =>
    db
      .prepare('INSERT OR IGNORE INTO tags (name, slug) VALUES (?, ?)')
      .bind(tag, tag.toLowerCase())
  )
  statements.push(db.prepare('DELETE FROM post_tags WHERE post_slug = ?').bind(slug))
  for (const tag of tags) {
    statements.push(
      db
        .prepare(
          `INSERT OR IGNORE INTO post_tags (post_slug, tag_id)
           SELECT ?, id FROM tags WHERE slug = ?`
        )
        .bind(slug, tag.toLowerCase())
    )
  }
  return statements
}

async function createPost(db, input = {}) {
  const slug = assertSlug(input.slug)
  const existing = await db.prepare('SELECT slug FROM posts WHERE slug = ?').bind(slug).first()
  if (existing) fail(409, `post already exists: ${slug}`)

  const post = {
    slug,
    title: normalizeText(input.title, 'title', 200),
    summary: normalizeText(input.summary, 'summary', 1000),
    date: input.date === undefined ? new Date().toISOString().slice(0, 10) : normalizeDate(input.date),
    tags: normalizeTags(input.tags),
    content: normalizeText(input.content, 'content', 500000),
    draft: input.draft === undefined ? true : normalizeDraft(input.draft),
    canonical: input.canonical === undefined || input.canonical === null ? null : normalizeCanonical(input.canonical),
    cover: input.cover === undefined || input.cover === null ? null : normalizeCover(input.cover),
  }

  const statements = [
    db
      .prepare(
        `INSERT INTO posts (slug, title, summary, date, content, draft, canonical, cover, created_at, updated_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))`
      )
      .bind(
        post.slug,
        post.title,
        post.summary,
        post.date,
        post.content,
        post.draft ? 1 : 0,
        post.canonical,
        post.cover ? JSON.stringify(post.cover) : null
      ),
    ...tagStatements(db, slug, post.tags),
  ]
  await db.batch(statements)
  return getPost(db, slug)
}

async function updatePost(db, slug, input = {}) {
  assertSlug(slug)
  const existing = await getPost(db, slug)
  if (!existing) fail(404, `post not found: ${slug}`)

  const fields = ['title', 'summary', 'date', 'tags', 'content', 'draft', 'canonical', 'cover']
  if (!fields.some((field) => input[field] !== undefined)) {
    fail(400, `no fields to update; provide one of: ${fields.join(', ')}`)
  }

  const post = { ...existing }
  if (input.title !== undefined) post.title = normalizeText(input.title, 'title', 200)
  if (input.summary !== undefined) post.summary = normalizeText(input.summary, 'summary', 1000)
  if (input.date !== undefined) post.date = normalizeDate(input.date)
  if (input.tags !== undefined) post.tags = normalizeTags(input.tags)
  if (input.content !== undefined) post.content = normalizeText(input.content, 'content', 500000)
  if (input.draft !== undefined) post.draft = normalizeDraft(input.draft)
  if (input.canonical !== undefined) post.canonical = normalizeCanonical(input.canonical)
  if (input.cover !== undefined) post.cover = normalizeCover(input.cover)

  const statements = [
    db
      .prepare(
        `UPDATE posts
         SET title = ?, summary = ?, date = ?, content = ?, draft = ?, canonical = ?, cover = ?,
             updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
         WHERE slug = ?`
      )
      .bind(
        post.title,
        post.summary,
        post.date,
        post.content ?? '',
        post.draft ? 1 : 0,
        post.canonical,
        post.cover ? JSON.stringify(post.cover) : null,
        slug
      ),
    ...tagStatements(db, slug, post.tags),
  ]
  await db.batch(statements)
  return getPost(db, slug)
}

async function deletePost(db, slug) {
  assertSlug(slug)
  const existing = await db.prepare('SELECT slug FROM posts WHERE slug = ?').bind(slug).first()
  if (!existing) fail(404, `post not found: ${slug}`)
  await db.batch([
    db.prepare('DELETE FROM post_tags WHERE post_slug = ?').bind(slug),
    db.prepare('DELETE FROM posts WHERE slug = ?').bind(slug),
    db.prepare('DELETE FROM tags WHERE id NOT IN (SELECT DISTINCT tag_id FROM post_tags)'),
  ])
  return { ok: true }
}

async function sha256(value) {
  const data = new TextEncoder().encode(value)
  return new Uint8Array(await crypto.subtle.digest('SHA-256', data))
}

async function safeEqual(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string') return false
  const [left, right] = await Promise.all([sha256(a), sha256(b)])
  let diff = 0
  for (let i = 0; i < left.length; i++) diff |= left[i] ^ right[i]
  return diff === 0
}

function getBearerToken(request) {
  const header = request.headers.get('authorization') || ''
  const match = header.match(/^Bearer\s+(.+)$/i)
  return match ? match[1].trim() : null
}

async function isAuthorized(request, env) {
  const expected = env.ADMIN_TOKEN
  if (typeof expected !== 'string' || !expected) return false
  const provided = getBearerToken(request)
  if (!provided) return false
  return safeEqual(provided, expected)
}

function json(data, status = 200, headers = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
      ...headers,
    },
  })
}

function unauthorized() {
  return json(
    { error: 'Unauthorized' },
    401,
    { 'www-authenticate': 'Bearer realm="njfamirm-blog-cms"' }
  )
}

function mcpDb() {
  if (!workerEnv.DB) throw new Error('D1 binding "DB" is not configured')
  return workerEnv.DB
}

function mcpResult(data) {
  return { content: [{ type: 'text', text: JSON.stringify(data, null, 2) }] }
}

function mcpError(error) {
  return {
    content: [{ type: 'text', text: `Error: ${error instanceof Error ? error.message : String(error)}` }],
    isError: true,
  }
}

function createMcpServer() {
  const server = new McpServer({ name: 'njfamirm-blog-cms', version: '1.0.0' })

  server.registerTool(
    'list_posts',
    {
      description:
        'List blog posts with metadata (newest first). Optionally filter by status (all/published/draft) or tag.',
      inputSchema: {
        status: z.enum(['all', 'published', 'draft']).optional(),
        tag: z.string().optional(),
      },
    },
    async (args) => {
      try {
        return mcpResult(await listPosts(mcpDb(), args))
      } catch (error) {
        return mcpError(error)
      }
    }
  )

  server.registerTool(
    'get_post',
    {
      description: 'Read one blog post by slug, including frontmatter fields and full Markdown content.',
      inputSchema: { slug: z.string() },
    },
    async ({ slug }) => {
      try {
        const post = await getPost(mcpDb(), slug)
        if (!post) throw new Error(`post not found: ${slug}`)
        return mcpResult(post)
      } catch (error) {
        return mcpError(error)
      }
    }
  )

  server.registerTool(
    'search_posts',
    {
      description: 'Search posts by text across title, summary, tags, and content.',
      inputSchema: {
        query: z.string(),
        status: z.enum(['all', 'published', 'draft']).optional(),
        tag: z.string().optional(),
        limit: z.number().int().min(1).max(100).optional(),
      },
    },
    async (args) => {
      try {
        return mcpResult(await searchPosts(mcpDb(), args))
      } catch (error) {
        return mcpError(error)
      }
    }
  )

  server.registerTool(
    'create_post',
    {
      description:
        'Create a new post in D1. Defaults to draft: true; pass draft: false to publish. Date defaults to today (UTC).',
      inputSchema: {
        slug: z.string(),
        title: z.string(),
        summary: z.string(),
        date: z.string().optional(),
        tags: z.array(z.string()),
        content: z.string(),
        draft: z.boolean().optional(),
        canonical: z.string().nullable().optional(),
        cover: z
          .object({ full: z.string(), thumb: z.string(), og: z.string() })
          .nullable()
          .optional(),
      },
    },
    async (args) => {
      try {
        return mcpResult(await createPost(mcpDb(), args))
      } catch (error) {
        return mcpError(error)
      }
    }
  )

  server.registerTool(
    'update_post',
    {
      description:
        'Update fields of an existing post. Only provided fields change. Set draft: false to publish.',
      inputSchema: {
        slug: z.string(),
        title: z.string().optional(),
        summary: z.string().optional(),
        date: z.string().optional(),
        tags: z.array(z.string()).optional(),
        content: z.string().optional(),
        draft: z.boolean().optional(),
        canonical: z.string().nullable().optional(),
        cover: z
          .object({ full: z.string(), thumb: z.string(), og: z.string() })
          .nullable()
          .optional(),
      },
    },
    async ({ slug, ...fields }) => {
      try {
        return mcpResult(await updatePost(mcpDb(), slug, fields))
      } catch (error) {
        return mcpError(error)
      }
    }
  )

  server.registerTool(
    'list_tags',
    {
      description: 'List all tags with post counts, most used first.',
      inputSchema: {},
    },
    async () => {
      try {
        return mcpResult(await listTags(mcpDb()))
      } catch (error) {
        return mcpError(error)
      }
    }
  )

  return server
}

const mcpHandler = createMcpHandler(createMcpServer)

async function handleApi(request, env, url) {
  const db = env.DB
  if (!db) fail(500, 'D1 binding "DB" is not configured')

  const path = url.pathname.replace(/\/+$/, '') || '/'

  if (path === '/api/tags' && request.method === 'GET') {
    return json(await listTags(db))
  }

  if (path === '/api/posts') {
    if (request.method === 'GET') {
      return json(
        await listPosts(db, {
          status: url.searchParams.get('status') ?? 'all',
          tag: url.searchParams.get('tag') ?? undefined,
        })
      )
    }
    if (request.method === 'POST') {
      const body = await request.json().catch(() => fail(400, 'invalid JSON body'))
      return json(await createPost(db, body), 201)
    }
    return json({ error: 'Method not allowed' }, 405, { allow: 'GET, POST' })
  }

  const match = path.match(/^\/api\/posts\/([^/]+)$/)
  if (match) {
    const slug = decodeURIComponent(match[1])
    if (request.method === 'GET') {
      const post = await getPost(db, slug)
      if (!post) fail(404, `post not found: ${slug}`)
      return json(post)
    }
    if (request.method === 'PUT' || request.method === 'PATCH') {
      const body = await request.json().catch(() => fail(400, 'invalid JSON body'))
      return json(await updatePost(db, slug, body))
    }
    if (request.method === 'DELETE') {
      return json(await deletePost(db, slug))
    }
    return json({ error: 'Method not allowed' }, 405, { allow: 'GET, PUT, PATCH, DELETE' })
  }

  return json({ error: 'Not found' }, 404)
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url)

    if (url.pathname === '/mcp') {
      if (request.method === 'OPTIONS') return mcpHandler(request, env, ctx)
      if (!(await isAuthorized(request, env))) return unauthorized()
      return mcpHandler(request, env, ctx)
    }

    if (url.pathname === '/health') return json({ ok: true })

    if (url.pathname === '/admin' || url.pathname === '/admin/') {
      return new Response(adminHtml, {
        headers: {
          'content-type': 'text/html; charset=utf-8',
          'cache-control': 'no-store',
        },
      })
    }

    if (url.pathname === '/') {
      return Response.redirect(new URL('/admin', url), 302)
    }

    if (url.pathname.startsWith('/api/')) {
      if (!(await isAuthorized(request, env))) return unauthorized()
      try {
        return await handleApi(request, env, url)
      } catch (error) {
        const status = error instanceof HttpError ? error.status : 500
        if (status === 500) console.error('CMS API error:', error instanceof Error ? error.message : error)
        return json({ error: error instanceof Error ? error.message : String(error) }, status)
      }
    }

    return json({ error: 'Not found' }, 404)
  },
}
