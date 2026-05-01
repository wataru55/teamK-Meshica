import type { NextRequest } from "next/server";

import { handleCompleteAuth } from "@/api/handler/auth/completeAuthHandler";

export const runtime = "nodejs";

export async function GET(request: NextRequest): Promise<Response> {
  return handleCompleteAuth(request);
}
