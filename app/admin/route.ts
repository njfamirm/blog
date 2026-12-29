import { adminHtml } from '@/lib/admin-html'

export const dynamic = 'force-dynamic'

export function GET() {
  return new Response(adminHtml, {
    headers: {
      'content-type': 'text/html; charset=utf-8',
      'cache-control': 'no-store',
    },
  })
}
