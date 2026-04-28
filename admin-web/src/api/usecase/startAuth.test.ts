import { describe, expect, it, vi } from "vitest";

import { AdminAuthInputError } from "@/api/domain/auth/models/errors";
import type {
  AdminAuthConfig,
  AdminIdentityGateway,
  OidcAuthorizationGateway,
} from "@/api/domain/auth/services/ports";

import { StartAuthUseCase } from "./startAuth";

const authConfig = {
  redirectUri: "https://admin.example.com/api/auth/callback",
  scope: "openid email profile",
} satisfies AdminAuthConfig;

const authorizationUrl =
  "https://idp.example.com/oauth2/authorize?client_id=client-1&identity_provider=Perman";

function createUseCase(): {
  identityGateway: AdminIdentityGateway;
  oidcGateway: OidcAuthorizationGateway;
  useCase: StartAuthUseCase;
} {
  const identityGateway = {
    startLogin: vi
      .fn<AdminIdentityGateway["startLogin"]>()
      .mockResolvedValue({ authorizationUrl }),
    syncIdentity: vi
      .fn<AdminIdentityGateway["syncIdentity"]>()
      .mockResolvedValue({ userId: "user-1" }),
  } satisfies AdminIdentityGateway;
  const oidcGateway = {
    createAuthorizationRequest: vi
      .fn<OidcAuthorizationGateway["createAuthorizationRequest"]>()
      .mockResolvedValue({
        codeChallenge: "code-challenge-1",
        state: "state-1",
        stateStorage: "oidc-state-storage-1",
      }),
    processAuthorizationCallback: vi
      .fn<OidcAuthorizationGateway["processAuthorizationCallback"]>()
      .mockResolvedValue({
        accessToken: "access-token-1",
        expiresAt: 1_700_001_000,
      }),
  } satisfies OidcAuthorizationGateway;

  return {
    identityGateway,
    oidcGateway,
    useCase: new StartAuthUseCase({
      authConfig,
      identityGateway,
      now: () => 1_700_000_000_000,
      oidcGateway,
    }),
  };
}

describe("StartAuthUseCase", () => {
  it("[正常系] emailからOIDC authorization URLとtransactionを作成する", async () => {
    const { identityGateway, oidcGateway, useCase } = createUseCase();

    const result = await useCase.execute({ email: "  admin@example.com  " });

    expect(identityGateway.startLogin).toHaveBeenCalledWith({
      email: "admin@example.com",
    });
    expect(oidcGateway.createAuthorizationRequest).toHaveBeenCalledWith({
      authConfig: {
        ...authConfig,
        authorizationEndpoint: "https://idp.example.com/oauth2/authorize",
        clientId: "client-1",
        providerOrigin: "https://idp.example.com",
        tokenEndpoint: "https://idp.example.com/oauth2/token",
      },
      state: { email: "admin@example.com" },
    });

    const builtUrl = new URL(result.authorizationUrl);
    expect(builtUrl.searchParams.get("client_id")).toBe("client-1");
    expect(builtUrl.searchParams.get("identity_provider")).toBe("Perman");
    expect(builtUrl.searchParams.get("code_challenge")).toBe(
      "code-challenge-1",
    );
    expect(builtUrl.searchParams.get("code_challenge_method")).toBe("S256");
    expect(builtUrl.searchParams.get("redirect_uri")).toBe(
      authConfig.redirectUri,
    );
    expect(builtUrl.searchParams.get("state")).toBe("state-1");
    expect(result.transaction).toEqual({
      authorizationEndpoint: "https://idp.example.com/oauth2/authorize",
      clientId: "client-1",
      codeChallenge: "code-challenge-1",
      createdAt: 1_700_000_000_000,
      email: "admin@example.com",
      oidcStateStorage: "oidc-state-storage-1",
      providerOrigin: "https://idp.example.com",
      redirectUri: authConfig.redirectUri,
      state: "state-1",
      tokenEndpoint: "https://idp.example.com/oauth2/token",
    });
  });

  it("[異常系] emailが不正な場合はAdminAuthInputErrorを返す", async () => {
    const { identityGateway, oidcGateway, useCase } = createUseCase();

    await expect(
      useCase.execute({ email: "not-an-email" }),
    ).rejects.toMatchObject({
      message: "メールアドレスの形式が正しくありません。",
      name: AdminAuthInputError.name,
    });
    expect(identityGateway.startLogin).not.toHaveBeenCalled();
    expect(oidcGateway.createAuthorizationRequest).not.toHaveBeenCalled();
  });
});
