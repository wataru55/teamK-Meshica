import type { NextRequest } from "next/server";

import { handleListUsers } from "@/api/handler/users/listUsersHandler";

export const runtime = "nodejs";

export async function GET(request: NextRequest): Promise<Response> {
  return handleListUsers(request);
}
