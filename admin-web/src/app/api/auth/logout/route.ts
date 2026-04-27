import type { NextRequest } from "next/server";

import { handleLogoutAuth } from "@/api/handler/auth/logoutAuthHandler";

export const runtime = "nodejs";

export async function POST(request: NextRequest): Promise<Response> {
  return handleLogoutAuth(request);
}
