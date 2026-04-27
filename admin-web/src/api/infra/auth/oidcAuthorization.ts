import { OidcClient, type StateStore } from "oidc-client-ts";

import type {
  AdminOidcConfig,
  OidcAuthorizationGateway,
} from "@/api/domain/auth/services/ports";
import { logBffDebugEvent } from "@/api/infra/http/bffDebugLogger";

class MemoryStateStore implements StateStore {
  readonly #items = new Map<string, string>();

  async set(key: string, value: string): Promise<void> {
    this.#items.set(key, value);
  }

  async get(key: string): Promise<string | null> {
    return this.#items.get(key) ?? null;
  }

  async remove(key: string): Promise<string | null> {
    const value = await this.get(key);
    this.#items.delete(key);

    return value;
  }

  async getAllKeys(): Promise<string[]> {
    return [...this.#items.keys()];
  }
}

class FixedStateStore implements StateStore {
  readonly #expectedState: string;
  #stateStorage: string | null;

  constructor(expectedState: string, stateStorage: string) {
    this.#expectedState = expectedState;
    this.#stateStorage = stateStorage;
  }

  async set(key: string, value: string): Promise<void> {
    if (key === this.#expectedState) {
      this.#stateStorage = value;
    }
  }

  async get(key: string): Promise<string | null> {
    return key === this.#expectedState ? this.#stateStorage : null;
  }

  async remove(key: string): Promise<string | null> {
    const value = await this.get(key);
    if (key === this.#expectedState) {
      this.#stateStorage = null;
    }

    return value;
  }

  async getAllKeys(): Promise<string[]> {
    return this.#stateStorage === null ? [] : [this.#expectedState];
  }
}

function createOidcClient(
  authConfig: AdminOidcConfig,
  stateStore: StateStore,
): OidcClient {
  return new OidcClient({
    authority: authConfig.providerOrigin,
    client_id: authConfig.clientId,
    loadUserInfo: false,
    metadata: {
      authorization_endpoint: authConfig.authorizationEndpoint,
      token_endpoint: authConfig.tokenEndpoint,
    },
    redirect_uri: authConfig.redirectUri,
    response_type: "code",
    scope: authConfig.scope,
    stateStore,
  });
}

export function createOidcAuthorizationGateway(): OidcAuthorizationGateway {
  return {
    async createAuthorizationRequest(input) {
      const stateStore = new MemoryStateStore();
      const signinRequest = await createOidcClient(
        input.authConfig,
        stateStore,
      ).createSigninRequest({
        skipUserInfo: true,
        state: input.state,
      });
      const codeChallenge = signinRequest.state.code_challenge;
      if (!codeChallenge) {
        throw new Error("OIDC code challenge was not generated");
      }

      const stateStorage = await stateStore.get(signinRequest.state.id);
      if (!stateStorage) {
        throw new Error("OIDC signin state was not stored");
      }

      return {
        codeChallenge,
        state: signinRequest.state.id,
        stateStorage,
      };
    },

    async processAuthorizationCallback(input) {
      const signinResponse = await createOidcClient(
        input.authConfig,
        new FixedStateStore(input.expectedState, input.stateStorage),
      ).processSigninResponse(input.callbackUrl);

      if (!signinResponse.access_token || !signinResponse.expires_at) {
        throw new Error("OIDC signin response token is missing");
      }
      logBffDebugEvent("auth.token_exchange.succeeded", {
        accessToken: signinResponse.access_token,
        accessTokenLength: signinResponse.access_token.length,
        expiresAt: signinResponse.expires_at,
        hasAccessToken: Boolean(signinResponse.access_token),
        tokenEndpoint: input.authConfig.tokenEndpoint,
      });

      return {
        accessToken: signinResponse.access_token,
        expiresAt: signinResponse.expires_at,
      };
    },
  };
}
