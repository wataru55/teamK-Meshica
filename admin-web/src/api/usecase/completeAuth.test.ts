import { describe, expect, it, vi } from "vitest";

import type { AdminAuthTransaction } from "@/api/domain/auth/models/session";
import type {
  AdminAuthConfig,
  AdminIdentityGateway,
  OidcAuthorizationGateway,
} from "@/api/domain/auth/services/ports";
import type { UserListItem } from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";

import { CompleteAuthUseCase } from "./completeAuth";

const authConfig = {
  redirectUri: "https://admin.example.com/api/auth/callback",
  scope: "openid email profile",
} satisfies AdminAuthConfig;

const transaction = {
  authorizationEndpoint: "https://idp.example.com/oauth2/authorize",
  clientId: "client-1",
  codeChallenge: "code-challenge-1",
  createdAt: 1_700_000_000_000,
  email: "admin@example.com",
  oidcStateStorage: "oidc-state-storage-1",
  providerOrigin: "https://idp.example.com",
  redirectUri: "https://admin.example.com/api/auth/callback",
  state: "state-1",
  tokenEndpoint: "https://idp.example.com/oauth2/token",
} satisfies AdminAuthTransaction;

const currentUser = {
  departmentNames: ["Admin"],
  email: "admin@example.com",
  id: "user-1",
  isActive: true,
  name: "管理者 太郎",
  organizationName: "Meshica",
} satisfies UserListItem;

function createUseCase(users: UserListItem[] = [currentUser]): {
  identityGateway: AdminIdentityGateway;
  oidcGateway: OidcAuthorizationGateway;
  searchUsers: UsersGateway["searchUsers"];
  useCase: CompleteAuthUseCase;
  usersGatewayFactory: (
    accessToken: string,
  ) => Pick<UsersGateway, "searchUsers">;
} {
  const identityGateway = {
    startLogin: vi.fn<AdminIdentityGateway["startLogin"]>().mockResolvedValue({
      authorizationUrl:
        "https://idp.example.com/oauth2/authorize?client_id=client-1",
    }),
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
  const searchUsers = vi
    .fn<UsersGateway["searchUsers"]>()
    .mockResolvedValue(users);
  const usersGatewayFactory = vi.fn<
    (accessToken: string) => Pick<UsersGateway, "searchUsers">
  >(() => ({ searchUsers }));

  return {
    identityGateway,
    oidcGateway,
    searchUsers,
    useCase: new CompleteAuthUseCase({
      authConfig,
      identityGateway,
      oidcGateway,
      usersGatewayFactory,
    }),
    usersGatewayFactory,
  };
}

describe("CompleteAuthUseCase", () => {
  it("[正常系] OIDC callbackを検証してsessionを作成する", async () => {
    const {
      identityGateway,
      oidcGateway,
      searchUsers,
      useCase,
      usersGatewayFactory,
    } = createUseCase();

    await expect(
      useCase.execute({
        callbackUrl: "https://admin.example.com/api/auth/callback?code=code-1",
        providerError: null,
        state: "state-1",
        transaction,
      }),
    ).resolves.toEqual({
      session: {
        accessToken: "access-token-1",
        expiresAt: 1_700_001_000,
        identity: {
          email: "admin@example.com",
          name: "管理者 太郎",
          userId: "user-1",
        },
      },
      status: "signedIn",
    });
    expect(oidcGateway.processAuthorizationCallback).toHaveBeenCalledWith({
      authConfig: {
        ...authConfig,
        authorizationEndpoint: transaction.authorizationEndpoint,
        clientId: transaction.clientId,
        providerOrigin: transaction.providerOrigin,
        tokenEndpoint: transaction.tokenEndpoint,
      },
      callbackUrl: "https://admin.example.com/api/auth/callback?code=code-1",
      expectedState: "state-1",
      stateStorage: "oidc-state-storage-1",
    });
    expect(identityGateway.syncIdentity).toHaveBeenCalledWith("access-token-1");
    expect(usersGatewayFactory).toHaveBeenCalledWith("access-token-1");
    expect(searchUsers).toHaveBeenCalledWith({
      query: "user-1",
      searchBy: "userId",
    });
  });

  it.each([
    ["provider error", { providerError: "access_denied" }],
    ["stateなし", { state: null }],
    ["state空文字", { state: "   " }],
    ["transactionなし", { transaction: null }],
    ["state不一致", { state: "state-2" }],
  ])("[正常系] %sの場合はloginへ戻す", async (_, override) => {
    const { oidcGateway, useCase } = createUseCase();

    await expect(
      useCase.execute({
        callbackUrl: "https://admin.example.com/api/auth/callback?code=code-1",
        providerError: null,
        state: "state-1",
        transaction,
        ...override,
      }),
    ).resolves.toEqual({ status: "redirectToLogin" });
    expect(oidcGateway.processAuthorizationCallback).not.toHaveBeenCalled();
  });

  it("[異常系] 認証済みidentityに対応するuserが見つからない場合はエラーにする", async () => {
    const { useCase } = createUseCase([]);

    await expect(
      useCase.execute({
        callbackUrl: "https://admin.example.com/api/auth/callback?code=code-1",
        providerError: null,
        state: "state-1",
        transaction,
      }),
    ).rejects.toThrow("Current admin user was not found");
  });
});
