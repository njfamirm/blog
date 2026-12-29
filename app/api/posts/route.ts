import {
  createPost,
  errorResponse,
  isAuthorized,
  json,
  listPosts,
  unauthorized,
} from '@/lib/cms.mjs'

export const dynamic = 'force-dynamic'

export async function GET(request: Request) {
  if (!(await isAuthorized(request))) return unauthorized()
  try {
    const url = new URL(request.url)
    return json(
      await listPosts({
        status: url.searchParams.get('status') ?? 'all',
        tag: url.searchParams.get('tag') ?? undefined,
      })
    )
  } catch (error) {
    return errorResponse(error)
  }
}

export async function POST(request: Request) {
  if (!(await isAuthorized(request))) return unauthorized()
  try {
    let body
    try {
      body = await request.json()
    } catch {
      return json({ error: 'invalid JSON body' }, 400)
    }
    return json(await createPost(body), 201)
  } catch (error) {
    return errorResponse(error)
  }
}
