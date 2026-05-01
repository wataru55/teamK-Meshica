import type { NextRequest } from "next/server";

function resolveAllowedOrigin(): string | null {
  const redirectUri =
    process.env.AUTH_REDIRECT_URI ?? process.env.NEXT_PUBLIC_AUTH_REDIRECT_URI;
  if (redirectUri === undefined || redirectUri.trim() === "") {
    return null;
  }

  return new URL(redirectUri).origin;
}

export function assertSameOriginRequest(request: NextRequest): void {
  const origin = request.headers.get("origin");
  const allowedOrigin = resolveAllowedOrigin() ?? request.nextUrl.origin;

  if (origin !== null && origin !== allowedOrigin) {
    throw new Error("Invalid request origin");
  }
}
