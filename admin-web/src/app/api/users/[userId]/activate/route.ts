import type { NextRequest } from "next/server";

import { handleActivateUser } from "@/api/handler/users/activateUserHandler";

type UserRouteContext = {
  params: Promise<{
    userId: string;
  }>;
};

export const runtime = "nodejs";

export async function POST(
  request: NextRequest,
  context: UserRouteContext,
): Promise<Response> {
  return handleActivateUser(request, context);
}
