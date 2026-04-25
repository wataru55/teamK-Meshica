import type { Transport } from "@connectrpc/connect";
import { createClient } from "@connectrpc/connect";

import {
  IdentityService,
  PkceCodeChallengeMethod,
} from "@/gen/public/auth/v1/identity_pb";
import { connectTransport } from "@/lib/connect";

export type IdentityApi = {
  startLogin: (input: {
    email: string;
    pkceCodeChallenge: string;
  }) => Promise<{ authorizationUrl: string }>;
  syncIdentity: (
    accessToken: string,
  ) => Promise<{ isNewUser: boolean; userId: string }>;
};

export function createIdentityApi(
  transport: Transport = connectTransport,
): IdentityApi {
  const client = createClient(IdentityService, transport);

  return {
    async startLogin(input) {
      const response = await client.startLogin({
        email: input.email,
        pkceCodeChallenge: input.pkceCodeChallenge,
        pkceCodeChallengeMethod: PkceCodeChallengeMethod.S256,
      });

      return {
        authorizationUrl: response.authorizationUrl,
      };
    },

    async syncIdentity(accessToken) {
      const response = await client.syncIdentity(
        {},
        {
          headers: {
            authorization: `Bearer ${accessToken}`,
          },
        },
      );

      if (!response.identity) {
        throw new Error("SyncIdentity response identity is missing");
      }

      return {
        isNewUser: response.isNewUser,
        userId: response.identity.userId,
      };
    },
  };
}
