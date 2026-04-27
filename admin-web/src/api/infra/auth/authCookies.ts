import { getIronSession, type SessionOptions } from "iron-session";
import type { NextRequest, NextResponse } from "next/server";
import { z } from "zod";

import {
  type AdminAuthTransaction,
  adminAuthTransactionSchema,
  getSessionCookieMaxAge,
  getTransactionCookieMaxAge,
  isSessionExpired,
  isTransactionExpired,
  type ServerAdminAuthSession,
  serverAdminAuthSessionSchema,
} from "@/api/domain/auth/models/session";
import { logBffDebugEvent } from "@/api/infra/http/bffDebugLogger";

const ADMIN_AUTH_SESSION_COOKIE_NAME = "meshica_admin_session";
const ADMIN_AUTH_TRANSACTION_COOKIE_NAME = "meshica_admin_auth_tx";

const adminAuthCookieSecretSchema = z.string().trim().min(32);
type AuthCookieEnvInput = Record<string, string | undefined>;

function getCookieSecureFlag(): boolean {
  return process.env.NODE_ENV === "production";
}

function readAdminAuthCookieSecret(
  env: AuthCookieEnvInput = process.env,
): string {
  return adminAuthCookieSecretSchema.parse(env.ADMIN_AUTH_COOKIE_SECRET);
}

function createAuthCookieOptions(
  cookieName: string,
  ttl = 0,
  maxAge?: number,
): SessionOptions {
  return {
    cookieName,
    cookieOptions: {
      httpOnly: true,
      ...(maxAge === undefined ? {} : { maxAge }),
      path: "/",
      sameSite: "lax",
      secure: getCookieSecureFlag(),
    },
    password: readAdminAuthCookieSecret(),
    ttl,
  };
}

function createEmptyCookieRequest(): Request {
  return new Request("http://localhost");
}

function readSetCookieHeader(response: NextResponse): string | null {
  return response.headers.get("set-cookie");
}

export async function readAdminAuthSessionCookie(
  request: NextRequest,
): Promise<ServerAdminAuthSession | null> {
  const cookieSession = await getIronSession<Partial<ServerAdminAuthSession>>(
    request,
    new Response(),
    createAuthCookieOptions(ADMIN_AUTH_SESSION_COOKIE_NAME),
  );
  const session = serverAdminAuthSessionSchema.safeParse(cookieSession);
  if (!session.success) {
    logBffDebugEvent("auth.session_cookie.read.invalid", {
      cookieName: ADMIN_AUTH_SESSION_COOKIE_NAME,
    });
    return null;
  }

  if (isSessionExpired(session.data)) {
    logBffDebugEvent("auth.session_cookie.read.expired", {
      cookieName: ADMIN_AUTH_SESSION_COOKIE_NAME,
      expiresAt: session.data.expiresAt,
      hasAccessToken: Boolean(session.data.accessToken),
    });
    return null;
  }

  logBffDebugEvent("auth.session_cookie.read.succeeded", {
    accessToken: session.data.accessToken,
    accessTokenLength: session.data.accessToken.length,
    cookieName: ADMIN_AUTH_SESSION_COOKIE_NAME,
    expiresAt: session.data.expiresAt,
    hasAccessToken: Boolean(session.data.accessToken),
    hasIdentity: session.data.identity !== undefined,
  });

  return session.data;
}

export async function setAdminAuthSessionCookie(
  response: NextResponse,
  session: ServerAdminAuthSession,
): Promise<void> {
  const parsedSession = serverAdminAuthSessionSchema.parse(session);
  const maxAge = getSessionCookieMaxAge(parsedSession);
  logBffDebugEvent("auth.session_cookie.save.requested", {
    accessToken: parsedSession.accessToken,
    accessTokenLength: parsedSession.accessToken.length,
    cookieName: ADMIN_AUTH_SESSION_COOKIE_NAME,
    expiresAt: parsedSession.expiresAt,
    hasAccessToken: Boolean(parsedSession.accessToken),
    hasIdentity: parsedSession.identity !== undefined,
    maxAge,
  });
  if (maxAge <= 0) {
    await clearAdminAuthSessionCookie(response);
    return;
  }

  const cookieSession = await getIronSession<Partial<ServerAdminAuthSession>>(
    createEmptyCookieRequest(),
    response,
    createAuthCookieOptions(ADMIN_AUTH_SESSION_COOKIE_NAME, maxAge, maxAge),
  );
  Object.assign(cookieSession, parsedSession);
  await cookieSession.save();
  const setCookieHeader = response.headers.get("set-cookie");
  logBffDebugEvent("auth.session_cookie.save.succeeded", {
    cookieName: ADMIN_AUTH_SESSION_COOKIE_NAME,
    hasSetCookieHeader: setCookieHeader !== null,
    setCookieHeader,
    setCookieHeaderLength: setCookieHeader?.length,
  });
}

export async function clearAdminAuthSessionCookie(
  response: NextResponse,
): Promise<void> {
  const cookieSession = await getIronSession<Record<string, never>>(
    createEmptyCookieRequest(),
    response,
    createAuthCookieOptions(ADMIN_AUTH_SESSION_COOKIE_NAME),
  );
  cookieSession.destroy();
  const setCookieHeader = readSetCookieHeader(response);
  logBffDebugEvent("auth.session_cookie.clear.succeeded", {
    cookieName: ADMIN_AUTH_SESSION_COOKIE_NAME,
    hasMaxAgeZero: setCookieHeader?.includes("Max-Age=0") ?? false,
    hasSetCookieHeader: setCookieHeader !== null,
    setCookieHeader,
    setCookieHeaderLength: setCookieHeader?.length,
  });
}

export async function readAdminAuthTransactionCookie(
  request: NextRequest,
): Promise<AdminAuthTransaction | null> {
  const cookieSession = await getIronSession<Partial<AdminAuthTransaction>>(
    request,
    new Response(),
    createAuthCookieOptions(ADMIN_AUTH_TRANSACTION_COOKIE_NAME),
  );
  const transaction = adminAuthTransactionSchema.safeParse(cookieSession);
  if (!transaction.success) {
    return null;
  }

  return isTransactionExpired(transaction.data) ? null : transaction.data;
}

export async function setAdminAuthTransactionCookie(
  response: NextResponse,
  transaction: AdminAuthTransaction,
): Promise<void> {
  const maxAge = getTransactionCookieMaxAge();
  const cookieSession = await getIronSession<Partial<AdminAuthTransaction>>(
    createEmptyCookieRequest(),
    response,
    createAuthCookieOptions(ADMIN_AUTH_TRANSACTION_COOKIE_NAME, maxAge, maxAge),
  );
  Object.assign(cookieSession, adminAuthTransactionSchema.parse(transaction));
  await cookieSession.save();
}

export async function clearAdminAuthTransactionCookie(
  response: NextResponse,
): Promise<void> {
  const cookieSession = await getIronSession<Record<string, never>>(
    createEmptyCookieRequest(),
    response,
    createAuthCookieOptions(ADMIN_AUTH_TRANSACTION_COOKIE_NAME),
  );
  cookieSession.destroy();
  const setCookieHeader = readSetCookieHeader(response);
  logBffDebugEvent("auth.transaction_cookie.clear.succeeded", {
    cookieName: ADMIN_AUTH_TRANSACTION_COOKIE_NAME,
    hasMaxAgeZero: setCookieHeader?.includes("Max-Age=0") ?? false,
    hasSetCookieHeader: setCookieHeader !== null,
    setCookieHeader,
    setCookieHeaderLength: setCookieHeader?.length,
  });
}
