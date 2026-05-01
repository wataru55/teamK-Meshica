import type { NextRequest } from "next/server";

export function assertSameOriginRequest(request: NextRequest): void {
  const origin = request.headers.get("origin");

  if (origin !== null && origin !== request.nextUrl.origin) {
    throw new Error("Invalid request origin");
  }
}
