import type { NextRequest } from "next/server";

import { handleGetAuthSession } from "@/api/handler/auth/getAuthSessionHandler";

export const runtime = "nodejs";

export async function GET(request: NextRequest): Promise<Response> {
  return handleGetAuthSession(request);
}
