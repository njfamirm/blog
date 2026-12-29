import {
  deletePost,
  errorResponse,
  getPost,
  isAuthorized,
  json,
  unauthorized,
  updatePost,
} from '@/lib/cms.mjs'

export const dynamic = 'force-dynamic'

export async function GET(
  request: Request,
  { params }: { params: Promise<{ slug: string }> }
) {
  if (!(await isAuthorized(request))) return unauthorized()
  try {
    const { slug } = await params
    const post = await getPost(slug)
    if (!post) return json({ error: `post not found: ${slug}` }, 404)
    return json(post)
  } catch (error) {
    return errorResponse(error)
  }
}

async function update(request: Request, slug: string) {
  if (!(await isAuthorized(request))) return unauthorized()
  try {
    let body
    try {
      body = await request.json()
    } catch {
      return json({ error: 'invalid JSON body' }, 400)
    }
    return json(await updatePost(slug, body))
  } catch (error) {
    return errorResponse(error)
  }
}

export async function PUT(
  request: Request,
  { params }: { params: Promise<{ slug: string }> }
) {
  const { slug } = await params
  return update(request, slug)
}

export async function PATCH(
  request: Request,
  { params }: { params: Promise<{ slug: string }> }
) {
  const { slug } = await params
  return update(request, slug)
}

export async function DELETE(
  request: Request,
  { params }: { params: Promise<{ slug: string }> }
) {
  if (!(await isAuthorized(request))) return unauthorized()
  try {
    const { slug } = await params
    return json(await deletePost(slug))
  } catch (error) {
    return errorResponse(error)
  }
}
