import type { AdminAuthTransaction } from "@/api/domain/auth/models/session";
import type {
  AdminAuthConfig,
  AdminIdentityGateway,
  CompleteAdminAuthCallbackResult,
  OidcAuthorizationGateway,
} from "@/api/domain/auth/services/ports";

type CompleteAuthUseCaseDependencies = {
  authConfig: AdminAuthConfig;
  identityGateway: AdminIdentityGateway;
  oidcGateway: OidcAuthorizationGateway;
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

  constructor({
    authConfig,
    identityGateway,
    oidcGateway,
  }: CompleteAuthUseCaseDependencies) {
    this.#authConfig = authConfig;
    this.#identityGateway = identityGateway;
    this.#oidcGateway = oidcGateway;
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

    return {
      session: {
        accessToken: tokenResult.accessToken,
        expiresAt: tokenResult.expiresAt,
        identity: {
          userId: identity.userId,
        },
      },
      status: "signedIn",
    };
  }
}
