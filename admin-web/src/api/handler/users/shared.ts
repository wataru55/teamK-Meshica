import { Code, ConnectError } from "@connectrpc/connect";
import { type NextRequest, NextResponse } from "next/server";

import type { ServerAdminAuthSession } from "@/api/domain/auth/models/session";
import { UsersInputError } from "@/api/domain/users/models/errors";
import type { UsersGateway } from "@/api/domain/users/services/ports";
import {
  clearAdminAuthSessionCookie,
  readAdminAuthSessionCookie,
} from "@/api/infra/auth/authCookies";
import {
  logBffDebugError,
  logBffDebugEvent,
  maskForLog,
} from "@/api/infra/http/bffDebugLogger";
import { assertSameOriginRequest } from "@/api/infra/http/csrf";
import { createBackendUsersGateway } from "@/api/infra/users/backendUsers";

type AuthenticatedUsersContext = {
  session: ServerAdminAuthSession;
  usersGateway: UsersGateway;
};

type AuthenticatedUsersHandler = (
  context: AuthenticatedUsersContext,
) => Promise<NextResponse>;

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

function resolveUsersErrorStatus(error: unknown): number {
  if (error instanceof UsersInputError) {
    return 400;
  }

  const connectError = ConnectError.from(error);
  if (connectError.code === Code.Unauthenticated) {
    return 401;
  }
  if (connectError.code === Code.PermissionDenied) {
    return 403;
  }

  return 500;
}

function resolveUsersErrorMessage(error: unknown): string {
  if (error instanceof UsersInputError) {
    return error.message;
  }

  const connectError = ConnectError.from(error);
  return connectError.rawMessage || connectError.message;
}

function unauthenticatedResponse(): NextResponse {
  return jsonNoStore(
    {
      code: "unauthenticated",
      message: "Authentication required",
    },
    { status: 401 },
  );
}

export async function withAuthenticatedUsersGateway(
  request: NextRequest,
  handler: AuthenticatedUsersHandler,
): Promise<NextResponse> {
  try {
    assertSameOriginRequest(request);
  } catch {
    logBffDebugEvent("users.rejected_origin", {
      origin: request.headers.get("origin"),
      path: request.nextUrl.pathname,
      requestOrigin: request.nextUrl.origin,
    });
    return jsonNoStore(
      {
        code: "permission_denied",
        message: "Invalid request origin",
      },
      { status: 403 },
    );
  }

  let session = null;
  try {
    session = await readAdminAuthSessionCookie(request);
  } catch (error) {
    logBffDebugError("users.session.failed_to_read_cookie", error, {
      path: request.nextUrl.pathname,
    });
    session = null;
  }

  if (session === null) {
    const response = unauthenticatedResponse();
    await clearAdminAuthSessionCookie(response);
    logBffDebugEvent("users.unauthenticated", {
      path: request.nextUrl.pathname,
    });

    return response;
  }

  try {
    logBffDebugEvent("users.authorized", {
      path: request.nextUrl.pathname,
      userId: maskForLog(session.identity?.userId),
    });
    return await handler({
      session,
      usersGateway: createBackendUsersGateway(session.accessToken),
    });
  } catch (error) {
    const response = jsonNoStore(
      {
        message: resolveUsersErrorMessage(error),
      },
      { status: resolveUsersErrorStatus(error) },
    );

    if (response.status === 401) {
      await clearAdminAuthSessionCookie(response);
    }
    logBffDebugError("users.failed", error, {
      path: request.nextUrl.pathname,
      status: response.status,
    });

    return response;
  }
}
