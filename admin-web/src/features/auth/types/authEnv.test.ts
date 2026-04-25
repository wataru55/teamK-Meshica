import { describe, expect, it } from "vitest";

import { readAdminAuthEnv, resolveAdminAuthRedirectUri } from "./authEnv";

describe("admin auth env", () => {
  it("[正常系] 管理画面のOIDC公開環境変数を読み込む", () => {
    expect(
      readAdminAuthEnv({
        NEXT_PUBLIC_AUTH_AUTHORITY: "https://auth.example.com",
        NEXT_PUBLIC_AUTH_CLIENT_ID: "client-id",
        NEXT_PUBLIC_AUTH_REDIRECT_URI:
          "https://admin.example.com/auth/callback",
      }),
    ).toEqual({
      NEXT_PUBLIC_AUTH_AUTHORITY: "https://auth.example.com",
      NEXT_PUBLIC_AUTH_CLIENT_ID: "client-id",
      NEXT_PUBLIC_AUTH_REDIRECT_URI: "https://admin.example.com/auth/callback",
      NEXT_PUBLIC_AUTH_SCOPE: "openid email profile",
    });
  });

  it("[正常系] redirect URI未指定時は現在originのcallback URLを使う", () => {
    const redirectUri = resolveAdminAuthRedirectUri(
      {
        location: {
          origin: "http://localhost:3000",
        } as Location,
      },
      readAdminAuthEnv({
        NEXT_PUBLIC_AUTH_AUTHORITY: "https://auth.example.com",
        NEXT_PUBLIC_AUTH_CLIENT_ID: "client-id",
      }),
    );

    expect(redirectUri).toBe("http://localhost:3000/auth/callback");
  });
});
