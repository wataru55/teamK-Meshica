import { type NextRequest, NextResponse } from "next/server";

import {
  clearAdminAuthSessionCookie,
  clearAdminAuthTransactionCookie,
} from "@/api/infra/auth/authCookies";
import { logBffDebugEvent } from "@/api/infra/http/bffDebugLogger";
import { assertSameOriginRequest } from "@/api/infra/http/csrf";
import { LogoutAuthUseCase } from "@/api/usecase/logoutAuth";

export async function handleLogoutAuth(
  request: NextRequest,
): Promise<NextResponse> {
  try {
    assertSameOriginRequest(request);
  } catch {
    logBffDebugEvent("auth.logout.rejected_origin", {
      origin: request.headers.get("origin"),
      requestOrigin: request.nextUrl.origin,
    });
    return NextResponse.json(
      { message: "Invalid request origin" },
      { status: 403 },
    );
  }

  const result = new LogoutAuthUseCase().execute();
  const response = new NextResponse(null, { status: 204 });
  if (result.clearSession) {
    await clearAdminAuthSessionCookie(response);
  }
  if (result.clearTransaction) {
    await clearAdminAuthTransactionCookie(response);
  }
  const setCookieHeader = response.headers.get("set-cookie");
  logBffDebugEvent("auth.logout.succeeded", {
    hasSetCookieHeader: setCookieHeader !== null,
    setCookieHeader,
    setCookieHeaderLength: setCookieHeader?.length,
  });

  return response;
}
