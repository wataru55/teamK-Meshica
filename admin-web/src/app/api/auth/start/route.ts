import type { NextRequest } from "next/server";

import { handleStartAuth } from "@/api/handler/auth/startAuthHandler";

export const runtime = "nodejs";

export async function POST(request: NextRequest): Promise<Response> {
  return handleStartAuth(request);
}
