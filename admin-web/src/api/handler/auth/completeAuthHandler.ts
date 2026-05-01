import { type NextRequest, NextResponse } from "next/server";

import {
  clearAdminAuthTransactionCookie,
  readAdminAuthTransactionCookie,
  setAdminAuthSessionCookie,
} from "@/api/infra/auth/authCookies";
import { createOidcAuthorizationGateway } from "@/api/infra/auth/oidcAuthorization";
import {
  logBffDebugError,
  logBffDebugEvent,
  maskForLog,
} from "@/api/infra/http/bffDebugLogger";
import { createBackendUsersGateway } from "@/api/infra/users/backendUsers";
import { CompleteAuthUseCase } from "@/api/usecase/completeAuth";
import {
  createIdentityGateway,
  createPublicUrl,
  readAuthConfig,
  redirectToLogin,
} from "./shared";

export async function handleCompleteAuth(
  request: NextRequest,
): Promise<NextResponse> {
  logBffDebugEvent("auth.callback.received", {
    callbackUrl: request.url,
    hasCode: request.nextUrl.searchParams.has("code"),
    hasError: request.nextUrl.searchParams.has("error"),
    hasState: request.nextUrl.searchParams.has("state"),
    state: request.nextUrl.searchParams.get("state"),
  });

  try {
    const authConfig = readAuthConfig(request.nextUrl.origin);
    const transaction = await readAdminAuthTransactionCookie(request);
    logBffDebugEvent("auth.callback.config", {
      providerOrigin: transaction?.providerOrigin,
      redirectUri: authConfig.redirectUri,
      scope: authConfig.scope,
      tokenEndpoint: transaction?.tokenEndpoint,
    });

    const useCase = new CompleteAuthUseCase({
      authConfig,
      identityGateway: createIdentityGateway(),
      oidcGateway: createOidcAuthorizationGateway(),
      usersGatewayFactory: createBackendUsersGateway,
    });
    const result = await useCase.execute({
      callbackUrl: request.url,
      providerError: request.nextUrl.searchParams.get("error"),
      state: request.nextUrl.searchParams.get("state"),
      transaction,
    });
    if (result.status === "redirectToLogin") {
      logBffDebugEvent("auth.callback.redirect_to_login");
      return redirectToLogin(request);
    }

    const redirectUrl = createPublicUrl("/", request);
    const response = NextResponse.redirect(redirectUrl);
    await setAdminAuthSessionCookie(response, result.session);
    await clearAdminAuthTransactionCookie(response);
    logBffDebugEvent("auth.callback.succeeded", {
      expiresAt: result.session.expiresAt,
      redirectUrl: redirectUrl.toString(),
      userEmail: maskForLog(result.session.identity.email),
      userId: maskForLog(result.session.identity.userId),
      userName: result.session.identity.name,
    });

    return response;
  } catch (error) {
    logBffDebugError("auth.callback.failed", error);
    return redirectToLogin(request);
  }
}
