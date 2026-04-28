import type { NextRequest, NextResponse } from "next/server";

import {
  clearAdminAuthSessionCookie,
  readAdminAuthSessionCookie,
} from "@/api/infra/auth/authCookies";
import {
  logBffDebugError,
  logBffDebugEvent,
  maskForLog,
} from "@/api/infra/http/bffDebugLogger";
import { GetAuthSessionUseCase } from "@/api/usecase/getAuthSession";
import { jsonNoStore } from "./shared";

export async function handleGetAuthSession(
  request: NextRequest,
): Promise<NextResponse> {
  try {
    const useCase = new GetAuthSessionUseCase();
    const result = useCase.execute(await readAdminAuthSessionCookie(request));
    if (result.authenticated) {
      logBffDebugEvent("auth.session.authenticated", {
        expiresAt: result.session.expiresAt,
        userEmail: maskForLog(result.session.identity.email),
        userId: maskForLog(result.session.identity.userId),
        userName: result.session.identity.name,
      });
      return jsonNoStore(result);
    }
  } catch (error) {
    logBffDebugError("auth.session.failed_to_read_cookie", error);
    // Malformed cookies are cleared below.
  }

  const response = jsonNoStore({ authenticated: false }, { status: 401 });
  await clearAdminAuthSessionCookie(response);
  logBffDebugEvent("auth.session.unauthenticated");

  return response;
}
