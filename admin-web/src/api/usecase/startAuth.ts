import {
  buildAdminAuthorizationUrl,
  readAdminAuthorizationUrlClientId,
  readAdminAuthorizationUrlOidcProvider,
} from "@/api/domain/auth/models/authorizationUrl";
import { adminLoginEmailSchema } from "@/api/domain/auth/models/email";
import { AdminAuthInputError } from "@/api/domain/auth/models/errors";
import type {
  AdminAuthConfig,
  AdminIdentityGateway,
  OidcAuthorizationGateway,
  StartAdminAuthResult,
} from "@/api/domain/auth/services/ports";

type StartAuthUseCaseDependencies = {
  authConfig: AdminAuthConfig;
  identityGateway: AdminIdentityGateway;
  now?: () => number;
  oidcGateway: OidcAuthorizationGateway;
};

export class StartAuthUseCase {
  readonly #authConfig: AdminAuthConfig;
  readonly #identityGateway: AdminIdentityGateway;
  readonly #now: () => number;
  readonly #oidcGateway: OidcAuthorizationGateway;

  constructor({
    authConfig,
    identityGateway,
    now = Date.now,
    oidcGateway,
  }: StartAuthUseCaseDependencies) {
    this.#authConfig = authConfig;
    this.#identityGateway = identityGateway;
    this.#now = now;
    this.#oidcGateway = oidcGateway;
  }

  async execute(input: { email: unknown }): Promise<StartAdminAuthResult> {
    const parsedEmail = adminLoginEmailSchema.safeParse(input.email);
    if (!parsedEmail.success) {
      throw new AdminAuthInputError(
        parsedEmail.error.issues[0]?.message ?? "入力内容を確認してください。",
      );
    }

    const startLoginResponse = await this.#identityGateway.startLogin({
      email: parsedEmail.data,
    });
    const oidcProvider = readAdminAuthorizationUrlOidcProvider(
      startLoginResponse.authorizationUrl,
    );
    const clientId = readAdminAuthorizationUrlClientId(
      startLoginResponse.authorizationUrl,
    );
    const oidcRequest = await this.#oidcGateway.createAuthorizationRequest({
      authConfig: {
        ...this.#authConfig,
        ...oidcProvider,
        clientId,
      },
      state: { email: parsedEmail.data },
    });

    return {
      authorizationUrl: buildAdminAuthorizationUrl({
        authorizationUrl: startLoginResponse.authorizationUrl,
        codeChallenge: oidcRequest.codeChallenge,
        redirectUri: this.#authConfig.redirectUri,
        state: oidcRequest.state,
      }),
      transaction: {
        authorizationEndpoint: oidcProvider.authorizationEndpoint,
        clientId,
        codeChallenge: oidcRequest.codeChallenge,
        createdAt: this.#now(),
        email: parsedEmail.data,
        oidcStateStorage: oidcRequest.stateStorage,
        providerOrigin: oidcProvider.providerOrigin,
        redirectUri: this.#authConfig.redirectUri,
        state: oidcRequest.state,
        tokenEndpoint: oidcProvider.tokenEndpoint,
      },
    };
  }
}
