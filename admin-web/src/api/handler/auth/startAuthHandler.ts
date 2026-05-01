import type { NextRequest, NextResponse } from "next/server";

import { setAdminAuthTransactionCookie } from "@/api/infra/auth/authCookies";
import {
  resolveAdminAuthErrorMessage,
  resolveAdminAuthErrorStatus,
} from "@/api/infra/auth/authErrorPresenter";
import { createOidcAuthorizationGateway } from "@/api/infra/auth/oidcAuthorization";
import {
  getEmailDomainForLog,
  logBffDebugError,
  logBffDebugEvent,
} from "@/api/infra/http/bffDebugLogger";
import { assertSameOriginRequest } from "@/api/infra/http/csrf";
import { StartAuthUseCase } from "@/api/usecase/startAuth";
import {
  createIdentityGateway,
  jsonNoStore,
  readAuthConfig,
  readEmailFromJson,
  readRequestJson,
} from "./shared";

export async function handleStartAuth(
  request: NextRequest,
): Promise<NextResponse> {
  try {
    assertSameOriginRequest(request);
  } catch {
    logBffDebugEvent("auth.start.rejected_origin", {
      origin: request.headers.get("origin"),
      requestOrigin: request.nextUrl.origin,
    });
    return jsonNoStore({ message: "Invalid request origin" }, { status: 403 });
  }

  try {
    const body = await readRequestJson(request);
    const email = readEmailFromJson(body);
    logBffDebugEvent("auth.start.received", {
      emailDomain: getEmailDomainForLog(email),
      path: request.nextUrl.pathname,
      requestUrl: request.url,
    });

    const authConfig = readAuthConfig(request.nextUrl.origin);
    logBffDebugEvent("auth.start.config", {
      redirectUri: authConfig.redirectUri,
      scope: authConfig.scope,
    });

    const useCase = new StartAuthUseCase({
      authConfig,
      identityGateway: createIdentityGateway(),
      oidcGateway: createOidcAuthorizationGateway(),
    });
    const result = await useCase.execute({
      email,
    });
    const response = jsonNoStore({ authorizationUrl: result.authorizationUrl });
    await setAdminAuthTransactionCookie(response, result.transaction);
    const authorizationUrl = new URL(result.authorizationUrl);
    logBffDebugEvent("auth.start.succeeded", {
      authHost: authorizationUrl.host,
      hasCodeChallenge: authorizationUrl.searchParams.has("code_challenge"),
      hasClientId: authorizationUrl.searchParams.has("client_id"),
      hasRedirectUri: authorizationUrl.searchParams.has("redirect_uri"),
      hasState: authorizationUrl.searchParams.has("state"),
      providerOrigin: result.transaction.providerOrigin,
      state: result.transaction.state,
      authorizationUrl: result.authorizationUrl,
      tokenEndpoint: result.transaction.tokenEndpoint,
    });

    return response;
  } catch (error) {
    logBffDebugError("auth.start.failed", error);
    return jsonNoStore(
      { message: resolveAdminAuthErrorMessage(error) },
      { status: resolveAdminAuthErrorStatus(error) },
    );
  }
}
