import { type NextRequest, NextResponse } from "next/server";

import { logBffDebugEvent, maskForLog } from "@/api/infra/http/bffDebugLogger";
import { ActivateUserUseCase } from "@/api/usecase/activateUser";
import { withAuthenticatedUsersGateway } from "./shared";

type UserRouteContext = {
  params: Promise<{
    userId: string;
  }>;
};

export async function handleActivateUser(
  request: NextRequest,
  context: UserRouteContext,
): Promise<NextResponse> {
  const { userId } = await context.params;

  return withAuthenticatedUsersGateway(request, async ({ usersGateway }) => {
    await new ActivateUserUseCase(usersGateway).execute({ userId });
    logBffDebugEvent("users.activate.succeeded", {
      targetUserId: maskForLog(userId),
    });

    return new NextResponse(null, { status: 204 });
  });
}
