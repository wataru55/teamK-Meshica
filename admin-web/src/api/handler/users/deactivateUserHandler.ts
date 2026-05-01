import { type NextRequest, NextResponse } from "next/server";

import { logBffDebugEvent, maskForLog } from "@/api/infra/http/bffDebugLogger";
import { DeactivateUserUseCase } from "@/api/usecase/deactivateUser";
import { withAuthenticatedUsersGateway } from "./shared";

type UserRouteContext = {
  params: Promise<{
    userId: string;
  }>;
};

export async function handleDeactivateUser(
  request: NextRequest,
  context: UserRouteContext,
): Promise<NextResponse> {
  const { userId } = await context.params;

  return withAuthenticatedUsersGateway(request, async ({ usersGateway }) => {
    await new DeactivateUserUseCase(usersGateway).execute({ userId });
    logBffDebugEvent("users.deactivate.succeeded", {
      targetUserId: maskForLog(userId),
    });

    return new NextResponse(null, { status: 204 });
  });
}
