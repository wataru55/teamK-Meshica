import { type NextRequest, NextResponse } from "next/server";

import type { AdminAuthConfig } from "@/api/domain/auth/services/ports";
import {
  clearAdminAuthSessionCookie,
  clearAdminAuthTransactionCookie,
} from "@/api/infra/auth/authCookies";
import {
  readAdminAuthServerEnv,
  resolveAdminAuthServerRedirectUri,
} from "@/api/infra/auth/authServerEnv";
import { createIdentityApi } from "@/api/infra/auth/identityApi";
import { createBackendConnectTransport } from "@/api/infra/connect/backendConnect";
import { logBffDebugEvent } from "@/api/infra/http/bffDebugLogger";

export function jsonNoStore(
  body: unknown,
  init: ResponseInit = {},
): NextResponse {
  const headers = new Headers(init.headers);
  headers.set("cache-control", "no-store");

  return NextResponse.json(body, {
    ...init,
    headers,
  });
}

export async function readRequestJson(request: NextRequest): Promise<unknown> {
  try {
    return await request.json();
  } catch {
    return null;
  }
}

export function readEmailFromJson(body: unknown): unknown {
  if (body !== null && typeof body === "object" && "email" in body) {
    return body.email;
  }

  return undefined;
}

function resolvePublicOrigin(request: NextRequest): string {
  const redirectUri =
    process.env.AUTH_REDIRECT_URI ?? process.env.NEXT_PUBLIC_AUTH_REDIRECT_URI;
  if (redirectUri !== undefined && redirectUri.trim() !== "") {
    return new URL(redirectUri).origin;
  }

  return request.nextUrl.origin;
}

export function createPublicUrl(pathname: string, request: NextRequest): URL {
  return new URL(pathname, resolvePublicOrigin(request));
}

export async function redirectToLogin(
  request: NextRequest,
): Promise<NextResponse> {
  const redirectUrl = createPublicUrl("/login", request);
  logBffDebugEvent("auth.redirect_to_login", {
    redirectUrl: redirectUrl.toString(),
    sourceUrl: request.url,
  });

  const response = NextResponse.redirect(redirectUrl);
  await clearAdminAuthSessionCookie(response);
  await clearAdminAuthTransactionCookie(response);

  return response;
}

export function readAuthConfig(origin: string): AdminAuthConfig {
  const env = readAdminAuthServerEnv();

  return {
    redirectUri: resolveAdminAuthServerRedirectUri(origin, env),
    scope: env.scope,
  };
}

export function createIdentityGateway() {
  return createIdentityApi(createBackendConnectTransport());
}
