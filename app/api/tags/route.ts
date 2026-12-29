import { errorResponse, isAuthorized, json, listTags, unauthorized } from '@/lib/cms.mjs'

export const dynamic = 'force-dynamic'

export async function GET(request: Request) {
  if (!(await isAuthorized(request))) return unauthorized()
  try {
    return json(await listTags())
  } catch (error) {
    return errorResponse(error)
  }
}
