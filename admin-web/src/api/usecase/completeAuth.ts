import type { AdminAuthTransaction } from "@/api/domain/auth/models/session";
import type {
  AdminAuthConfig,
  AdminIdentityGateway,
  CompleteAdminAuthCallbackResult,
  OidcAuthorizationGateway,
} from "@/api/domain/auth/services/ports";
import type { UserListItem } from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";

type CompleteAuthUseCaseDependencies = {
  authConfig: AdminAuthConfig;
  identityGateway: AdminIdentityGateway;
  oidcGateway: OidcAuthorizationGateway;
  usersGatewayFactory: (
    accessToken: string,
  ) => Pick<UsersGateway, "searchUsers">;
};

type CompleteAdminAuthCallbackInput = {
  callbackUrl: string;
  providerError: string | null;
  state: string | null;
  transaction: AdminAuthTransaction | null;
};

export class CompleteAuthUseCase {
  readonly #authConfig: AdminAuthConfig;
  readonly #identityGateway: AdminIdentityGateway;
  readonly #oidcGateway: OidcAuthorizationGateway;
  readonly #usersGatewayFactory: (
    accessToken: string,
  ) => Pick<UsersGateway, "searchUsers">;

  constructor({
    authConfig,
    identityGateway,
    oidcGateway,
    usersGatewayFactory,
  }: CompleteAuthUseCaseDependencies) {
    this.#authConfig = authConfig;
    this.#identityGateway = identityGateway;
    this.#oidcGateway = oidcGateway;
    this.#usersGatewayFactory = usersGatewayFactory;
  }

  async execute(
    input: CompleteAdminAuthCallbackInput,
  ): Promise<CompleteAdminAuthCallbackResult> {
    if (
      input.providerError !== null ||
      input.state === null ||
      input.state.trim() === "" ||
      input.transaction === null ||
      input.transaction.state !== input.state
    ) {
      return { status: "redirectToLogin" };
    }

    const tokenResult = await this.#oidcGateway.processAuthorizationCallback({
      authConfig: {
        ...this.#authConfig,
        authorizationEndpoint: input.transaction.authorizationEndpoint,
        clientId: input.transaction.clientId,
        providerOrigin: input.transaction.providerOrigin,
        tokenEndpoint: input.transaction.tokenEndpoint,
      },
      callbackUrl: input.callbackUrl,
      expectedState: input.transaction.state,
      stateStorage: input.transaction.oidcStateStorage,
    });
    const identity = await this.#identityGateway.syncIdentity(
      tokenResult.accessToken,
    );
    const currentUser = await this.#resolveCurrentUser(
      tokenResult.accessToken,
      identity.userId,
    );

    return {
      session: {
        accessToken: tokenResult.accessToken,
        expiresAt: tokenResult.expiresAt,
        identity: {
          email: currentUser.email,
          name: currentUser.name,
          userId: currentUser.id,
        },
      },
      status: "signedIn",
    };
  }

  async #resolveCurrentUser(
    accessToken: string,
    userId: string,
  ): Promise<UserListItem> {
    const users = await this.#usersGatewayFactory(accessToken).searchUsers({
      query: userId,
      searchBy: "userId",
    });
    const currentUser = users.find((user) => user.id === userId);
    if (currentUser === undefined) {
      throw new Error("Current admin user was not found");
    }

    return currentUser;
  }
}
