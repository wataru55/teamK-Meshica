import { createClient, type Transport } from "@connectrpc/connect";

import {
  type UserSearchInput,
  usersListItemSchema,
} from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";
import { createBackendConnectTransport } from "@/api/infra/connect/backendConnect";
import { AdminService, type User } from "@/gen/public/admin/v1/admin_pb";

function mapUser(user: User) {
  return usersListItemSchema.parse({
    departmentNames: [],
    email: user.email,
    id: user.id,
    isActive: user.isActive,
    name: user.name,
    organizationName: user.organization?.name ?? "-",
  });
}

function createAuthorizationHeaders(accessToken: string): HeadersInit {
  return {
    authorization: `Bearer ${accessToken}`,
  };
}

export function createBackendUsersGateway(
  accessToken: string,
  transport: Transport = createBackendConnectTransport(),
): UsersGateway {
  const client = createClient(AdminService, transport);
  const headers = createAuthorizationHeaders(accessToken);

  return {
    async activateUser(userId) {
      await client.updateUserActivation(
        { isActive: true, userId },
        { headers },
      );
    },

    async deactivateUser(userId) {
      await client.updateUserActivation(
        { isActive: false, userId },
        { headers },
      );
    },

    async getAllUsers() {
      const response = await client.listUsers({}, { headers });
      return response.users.map(mapUser);
    },

    async searchUsers(input: UserSearchInput) {
      const response = await client.searchUsers(
        {
          search: {
            case: input.searchBy,
            value: input.query,
          },
        },
        { headers },
      );

      return response.users.map(mapUser);
    },
  };
}
