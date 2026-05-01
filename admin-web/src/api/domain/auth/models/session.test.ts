import { describe, expect, it } from "vitest";

import {
  adminAuthTransactionSchema,
  getSessionCookieMaxAge,
  getTransactionCookieMaxAge,
  isSessionExpired,
  isTransactionExpired,
  type ServerAdminAuthSession,
  serverAdminAuthSessionSchema,
  toClientAdminAuthSession,
} from "./session";

const validIdentity = {
  email: "admin@example.com",
  name: "管理者 太郎",
  userId: "user-1",
};

const validSession = {
  accessToken: "access-token-1",
  expiresAt: 1_700_000_000,
  identity: validIdentity,
} satisfies ServerAdminAuthSession;

describe("serverAdminAuthSessionSchema", () => {
  it("[正常系] serverAdminAuthSessionSchemaをパースする", () => {
    expect(serverAdminAuthSessionSchema.parse(validSession)).toEqual(
      validSession,
    );
  });

  it("[正常系] identityのemailとnameは前後の空白を取り除いた値を使用する", () => {
    expect(
      serverAdminAuthSessionSchema.parse({
        ...validSession,
        identity: {
          email: "  admin@example.com  ",
          name: "  管理者 太郎  ",
          userId: "user-1",
        },
      }).identity,
    ).toEqual(validIdentity);
  });

  it("[異常系] identityが無いsessionはエラーになる", () => {
    const result = serverAdminAuthSessionSchema.safeParse({
      accessToken: "access-token-1",
      expiresAt: 1_700_000_000,
    });

    expect(result.success).toBe(false);
  });

  it("[異常系] accessTokenが空のsessionはエラーになる", () => {
    const result = serverAdminAuthSessionSchema.safeParse({
      ...validSession,
      accessToken: "",
    });

    expect(result.success).toBe(false);
  });
});

describe("adminAuthTransactionSchema", () => {
  it("[正常系] adminAuthTransactionSchemaをパースする", () => {
    expect(
      adminAuthTransactionSchema.parse({
        authorizationEndpoint: "https://example.com/oauth2/authorize",
        clientId: "client-1",
        codeChallenge: "code-challenge-1",
        createdAt: 1_700_000_000_000,
        email: "admin@example.com",
        oidcStateStorage: "oidc-state-storage-1",
        providerOrigin: "https://example.com",
        redirectUri: "https://admin.example.com/api/auth/callback",
        state: "state-1",
        tokenEndpoint: "https://example.com/oauth2/token",
      }),
    ).toEqual({
      authorizationEndpoint: "https://example.com/oauth2/authorize",
      clientId: "client-1",
      codeChallenge: "code-challenge-1",
      createdAt: 1_700_000_000_000,
      email: "admin@example.com",
      oidcStateStorage: "oidc-state-storage-1",
      providerOrigin: "https://example.com",
      redirectUri: "https://admin.example.com/api/auth/callback",
      state: "state-1",
      tokenEndpoint: "https://example.com/oauth2/token",
    });
  });

  it("[異常系] URL形式でないendpointはエラーになる", () => {
    const result = adminAuthTransactionSchema.safeParse({
      authorizationEndpoint: "not-a-url",
      clientId: "client-1",
      codeChallenge: "code-challenge-1",
      createdAt: 1_700_000_000_000,
      email: "admin@example.com",
      oidcStateStorage: "oidc-state-storage-1",
      providerOrigin: "https://example.com",
      redirectUri: "https://admin.example.com/api/auth/callback",
      state: "state-1",
      tokenEndpoint: "https://example.com/oauth2/token",
    });

    expect(result.success).toBe(false);
  });
});

describe("isSessionExpired", () => {
  it("[正常系] 期限切れのsessionにはtrueを返す", () => {
    expect(isSessionExpired({ expiresAt: 1_030 }, 1_000)).toBe(true);
    expect(isSessionExpired({ expiresAt: 1_031 }, 1_000)).toBe(false);
  });
});

describe("getSessionCookieMaxAge", () => {
  it("[正常系] sessionの期限から30秒のclock skewを引いたmax-ageを返す", () => {
    expect(getSessionCookieMaxAge({ expiresAt: 1_100 }, 1_000)).toBe(70);
  });

  it("[正常系] 既に期限切れのsessionはmax-age 0を返す", () => {
    expect(getSessionCookieMaxAge({ expiresAt: 1_030 }, 1_000)).toBe(0);
  });
});

describe("isTransactionExpired", () => {
  it("[正常系] 作成から5分以上経過したtransactionは期限切れになる", () => {
    expect(isTransactionExpired({ createdAt: 1_000 }, 300_999)).toBe(false);
    expect(isTransactionExpired({ createdAt: 1_000 }, 301_000)).toBe(true);
  });
});

describe("getTransactionCookieMaxAge", () => {
  it("[正常系] transactionのmax-ageとして5分を返す", () => {
    expect(getTransactionCookieMaxAge()).toBe(300);
  });
});

describe("toClientAdminAuthSession", () => {
  it("[正常系] clientへ返すsessionからaccessTokenを除外する", () => {
    expect(toClientAdminAuthSession(validSession)).toEqual({
      expiresAt: validSession.expiresAt,
      identity: validIdentity,
    });
  });
});
