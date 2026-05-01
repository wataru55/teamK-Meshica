import type { NextRequest, NextResponse } from "next/server";

import { logBffDebugEvent } from "@/api/infra/http/bffDebugLogger";
import { ListUsersUseCase } from "@/api/usecase/listUsers";
import { jsonNoStore, withAuthenticatedUsersGateway } from "./shared";

export async function handleListUsers(
  request: NextRequest,
): Promise<NextResponse> {
  return withAuthenticatedUsersGateway(request, async ({ usersGateway }) => {
    const result = await new ListUsersUseCase(usersGateway).execute();
    logBffDebugEvent("users.list.succeeded", {
      count: result.users.length,
    });

    return jsonNoStore(result);
  });
}
