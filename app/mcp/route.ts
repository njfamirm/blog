import { handleMcp, isAuthorized, unauthorized } from '@/lib/cms.mjs'

export const dynamic = 'force-dynamic'

async function handle(request: Request) {
  if (request.method === 'OPTIONS') return handleMcp(request)
  if (!(await isAuthorized(request))) return unauthorized()
  return handleMcp(request)
}

export const OPTIONS = handle
export const GET = handle
export const POST = handle
export const DELETE = handle
