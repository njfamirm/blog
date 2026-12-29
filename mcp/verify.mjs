#!/usr/bin/env node
import assert from 'node:assert/strict'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { Client } from '@modelcontextprotocol/sdk/client/index.js'
import { StdioClientTransport } from '@modelcontextprotocol/sdk/client/stdio.js'

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'blog-mcp-verify-'))
const sourceDir = path.join(REPO_ROOT, 'content/blog')

for (const slug of ['not-invented-here-audit', 'git-separate']) {
  fs.copyFileSync(
    path.join(sourceDir, `${slug}.md`),
    path.join(tmpDir, `${slug}.md`)
  )
}

const env = Object.fromEntries(
  Object.entries(process.env).filter(([, value]) => typeof value === 'string')
)
env.BLOG_CONTENT_DIR = tmpDir

const transport = new StdioClientTransport({
  command: process.execPath,
  args: [path.join(REPO_ROOT, 'mcp/server.mjs')],
  env,
})
const client = new Client({ name: 'blog-mcp-verify', version: '1.0.0' })

async function call(name, args = {}) {
  const result = await client.callTool({ name, arguments: args })
  const text = result.content?.[0]?.text ?? ''
  if (result.isError) return { isError: true, text, data: null }
  return { isError: false, text, data: JSON.parse(text) }
}

try {
  await client.connect(transport)
  console.log('connected (initialize ok)')

  const { tools } = await client.listTools()
  const names = tools.map((tool) => tool.name).sort()
  assert.deepEqual(names, [
    'create_post',
    'get_post',
    'list_posts',
    'list_tags',
    'search_posts',
    'update_post',
  ])
  console.log('tools/list ok:', names.join(', '))

  const listed = await call('list_posts')
  assert.equal(listed.isError, false)
  assert.equal(listed.data.length, 2)
  assert.equal(listed.data[0].slug, 'not-invented-here-audit')
  console.log('tools/call list_posts ok')

  const fetched = await call('get_post', { slug: 'not-invented-here-audit' })
  assert.equal(fetched.isError, false)
  assert.equal(fetched.data.draft, false)
  assert.ok(fetched.data.title.includes('Not-Invented-Here'))
  assert.ok(fetched.data.content.length > 100)
  console.log('tools/call get_post ok')

  const searched = await call('search_posts', { query: 'database' })
  assert.equal(searched.isError, false)
  assert.ok(searched.data.some((post) => post.slug === 'not-invented-here-audit'))
  console.log('tools/call search_posts ok')

  const created = await call('create_post', {
    slug: 'verify-mcp-post',
    title: 'Verify MCP Post',
    summary: 'Created by the MCP verification script.',
    date: '2026-12-29',
    tags: ['AI', 'MCP'],
    content: 'Hello from the verification script.\n\nThis is a second paragraph.',
  })
  assert.equal(created.isError, false)
  assert.equal(created.data.draft, true)
  assert.ok(fs.existsSync(path.join(tmpDir, 'verify-mcp-post.md')))
  console.log('tools/call create_post ok')

  const updated = await call('update_post', {
    slug: 'verify-mcp-post',
    title: 'Updated MCP Post',
    draft: false,
  })
  assert.equal(updated.isError, false)
  assert.equal(updated.data.title, 'Updated MCP Post')
  assert.equal(updated.data.draft, false)
  assert.ok(!fs.readFileSync(path.join(tmpDir, 'verify-mcp-post.md'), 'utf8').includes('draft:'))
  console.log('tools/call update_post ok')

  const badSlug = await call('create_post', {
    slug: '../escape',
    title: 'Bad',
    summary: 'Bad',
    tags: ['AI'],
    content: 'Bad',
  })
  assert.equal(badSlug.isError, true)
  console.log('path traversal rejection ok')

  const tags = await call('list_tags')
  assert.equal(tags.isError, false)
  assert.ok(tags.data.some((tag) => tag.slug === 'ai'))
  console.log('tools/call list_tags ok')

  console.log('ALL MCP VERIFY CHECKS PASSED')
} finally {
  await client.close().catch(() => {})
  fs.rmSync(tmpDir, { recursive: true, force: true })
}
