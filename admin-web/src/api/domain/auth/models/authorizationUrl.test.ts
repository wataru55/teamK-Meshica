import { describe, expect, it } from "vitest";

import {
  buildAdminAuthorizationUrl,
  readAdminAuthorizationUrlClientId,
  readAdminAuthorizationUrlOidcProvider,
} from "./authorizationUrl";

describe("buildAdminAuthorizationUrl", () => {
  it("[正常系] authorization_urlに対してPKCE/redirect/stateを付与する", () => {
    const builtUrl = buildAdminAuthorizationUrl({
      authorizationUrl:
        "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize?client_id=client-1&identity_provider=Perman",
      codeChallenge: "code-challenge-1",
      redirectUri: "https://admin.example.com/api/auth/callback",
      state: "  state-1  ",
    });

    const url = new URL(builtUrl);
    expect(url.origin).toBe(
      "https://example.auth.ap-northeast-1.amazoncognito.com",
    );
    expect(url.pathname).toBe("/oauth2/authorize");
    expect(url.searchParams.get("client_id")).toBe("client-1");
    expect(url.searchParams.get("identity_provider")).toBe("Perman");
    expect(url.searchParams.get("code_challenge")).toBe("code-challenge-1");
    expect(url.searchParams.get("code_challenge_method")).toBe("S256");
    expect(url.searchParams.get("redirect_uri")).toBe(
      "https://admin.example.com/api/auth/callback",
    );
    expect(url.searchParams.get("state")).toBe("state-1");
  });

  it("[異常系] stateが空の場合はエラーになる", () => {
    expect(() =>
      buildAdminAuthorizationUrl({
        authorizationUrl:
          "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize?client_id=client-1",
        codeChallenge: "code-challenge-1",
        redirectUri: "https://admin.example.com/api/auth/callback",
        state: "  ",
      }),
    ).toThrow("OIDC state is required");
  });

  it("[異常系] client_idが無いauthorization_urlはエラーになる", () => {
    expect(() =>
      buildAdminAuthorizationUrl({
        authorizationUrl:
          "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize",
        codeChallenge: "code-challenge-1",
        redirectUri: "https://admin.example.com/api/auth/callback",
        state: "state-1",
      }),
    ).toThrow("Invalid authorization_url client_id");
  });
});

describe("readAdminAuthorizationUrlClientId", () => {
  it("[正常系] authorization_urlからclient_idを取得する", () => {
    expect(
      readAdminAuthorizationUrlClientId(
        "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize?client_id=client-1",
      ),
    ).toBe("client-1");
  });

  it("[異常系] http/https以外のauthorization_urlはエラーになる", () => {
    expect(() =>
      readAdminAuthorizationUrlClientId("ftp://example.com?client_id=client-1"),
    ).toThrow("Invalid authorization_url protocol");
  });
});

describe("readAdminAuthorizationUrlOidcProvider", () => {
  it("[正常系] authorization_urlのoriginからOIDC endpointを解決する", () => {
    expect(
      readAdminAuthorizationUrlOidcProvider(
        "https://example.auth.ap-northeast-1.amazoncognito.com/custom/path?client_id=client-1",
      ),
    ).toEqual({
      authorizationEndpoint:
        "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize",
      providerOrigin: "https://example.auth.ap-northeast-1.amazoncognito.com",
      tokenEndpoint:
        "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/token",
    });
  });
});
