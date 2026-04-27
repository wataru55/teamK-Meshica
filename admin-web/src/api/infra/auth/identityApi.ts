import type { Transport } from "@connectrpc/connect";
import { createClient } from "@connectrpc/connect";

import type { AdminIdentityGateway } from "@/api/domain/auth/services/ports";
import {
  logBffDebugError,
  logBffDebugEvent,
} from "@/api/infra/http/bffDebugLogger";
import { IdentityService } from "@/gen/public/auth/v1/identity_pb";

export function createIdentityApi(transport: Transport): IdentityApi {
  const client = createClient(IdentityService, transport);

  return {
    async startLogin(input) {
      const response = await client.startLogin({
        email: input.email,
      });

      return {
        authorizationUrl: response.authorizationUrl,
      };
    },

    async syncIdentity(accessToken) {
      logBffDebugEvent("auth.sync_identity.started", {
        accessToken,
        accessTokenLength: accessToken.length,
        hasAccessToken: Boolean(accessToken),
      });

      try {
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

        logBffDebugEvent("auth.sync_identity.succeeded", {
          userId: response.identity.userId,
        });

        return {
          userId: response.identity.userId,
        };
      } catch (error) {
        logBffDebugError("auth.sync_identity.failed", error, {
          accessToken,
          accessTokenLength: accessToken.length,
          hasAccessToken: Boolean(accessToken),
        });
        throw error;
      }
    },
  };
}

type IdentityApi = AdminIdentityGateway;
