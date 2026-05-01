import type { NextRequest } from "next/server";
import { afterEach, describe, expect, it } from "vitest";

import { assertSameOriginRequest } from "./csrf";

function createRequest({
  origin,
  requestUrl,
}: {
  origin: string | null;
  requestUrl: string;
}): NextRequest {
  const headers = new Headers();
  if (origin !== null) {
    headers.set("origin", origin);
  }

  return {
    headers,
    nextUrl: new URL(requestUrl),
  } as NextRequest;
}

describe("assertSameOriginRequest", () => {
  afterEach(() => {
    delete process.env.AUTH_REDIRECT_URI;
    delete process.env.NEXT_PUBLIC_AUTH_REDIRECT_URI;
  });

  it("[正常系] AUTH_REDIRECT_URIのoriginと一致するoriginを許可する", () => {
    process.env.AUTH_REDIRECT_URI =
      "https://admin.example.com/api/auth/callback";

    expect(() =>
      assertSameOriginRequest(
        createRequest({
          origin: "https://admin.example.com",
          requestUrl: "https://localhost:3000/api/auth/start",
        }),
      ),
    ).not.toThrow();
  });

  it("[正常系] AUTH_REDIRECT_URIが無い場合はrequest originと一致するoriginを許可する", () => {
    expect(() =>
      assertSameOriginRequest(
        createRequest({
          origin: "https://admin.example.com",
          requestUrl: "https://admin.example.com/api/auth/start",
        }),
      ),
    ).not.toThrow();
  });

  it("[異常系] 許可originと一致しないoriginは拒否する", () => {
    process.env.AUTH_REDIRECT_URI =
      "https://admin.example.com/api/auth/callback";

    expect(() =>
      assertSameOriginRequest(
        createRequest({
          origin: "https://evil.example.com",
          requestUrl: "https://localhost:3000/api/auth/start",
        }),
      ),
    ).toThrow("Invalid request origin");
  });
});
