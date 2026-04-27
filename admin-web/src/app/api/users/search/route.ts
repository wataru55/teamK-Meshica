import type { NextRequest } from "next/server";

import { handleSearchUsers } from "@/api/handler/users/searchUsersHandler";

export const runtime = "nodejs";

export async function POST(request: NextRequest): Promise<Response> {
  return handleSearchUsers(request);
}
