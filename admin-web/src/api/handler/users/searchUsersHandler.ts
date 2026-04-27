import type { NextRequest, NextResponse } from "next/server";

import { logBffDebugEvent } from "@/api/infra/http/bffDebugLogger";
import { SearchUsersUseCase } from "@/api/usecase/searchUsers";
import {
  jsonNoStore,
  readRequestJson,
  withAuthenticatedUsersGateway,
} from "./shared";

export async function handleSearchUsers(
  request: NextRequest,
): Promise<NextResponse> {
  return withAuthenticatedUsersGateway(request, async ({ usersGateway }) => {
    const result = await new SearchUsersUseCase(usersGateway).execute(
      await readRequestJson(request),
    );
    logBffDebugEvent("users.search.succeeded", {
      count: result.users.length,
    });

    return jsonNoStore(result);
  });
}
