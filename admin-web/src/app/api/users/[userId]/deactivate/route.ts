import type { NextRequest } from "next/server";

import { handleDeactivateUser } from "@/api/handler/users/deactivateUserHandler";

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
  return handleDeactivateUser(request, context);
}
