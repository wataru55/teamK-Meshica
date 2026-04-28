import type { Transport } from "@connectrpc/connect";
import { createClient } from "@connectrpc/connect";
import {
  type AdminUserListItem,
  adminUserListItemSchema,
  adminUsersListSchema,
  type UserSearchInput,
  userSearchInputSchema,
} from "@/features/users/types";
import { buildDepartmentNames } from "@/features/users/utils";
import { AdminService, type User } from "@/gen/public/admin/v1/admin_pb";
import { connectTransport } from "@/lib/connect";

export type AdminUsersApi = {
  activateAdminUser: (userId: string) => Promise<void>;
  deactivateAdminUser: (userId: string) => Promise<void>;
  getAllAdminUsers: () => Promise<AdminUserListItem[]>;
  searchUsers: (input: UserSearchInput) => Promise<AdminUserListItem[]>;
};

function mapAdminUser(user: User): AdminUserListItem {
  return adminUserListItemSchema.parse({
    id: user.id,
    name: user.name,
    email: user.email,
    organizationName: user.organization?.name ?? "-",
    departmentNames: buildDepartmentNames(user.departments),
  });
}

export function createAdminUsersApi(
  transport: Transport = connectTransport,
): AdminUsersApi {
  const adminClient = createClient(AdminService, transport);

  return {
    async getAllAdminUsers(): Promise<AdminUserListItem[]> {
      const response = await adminClient.getAllUsers({});
      return adminUsersListSchema.parse(response.users.map(mapAdminUser));
    },

    async searchUsers(input: UserSearchInput): Promise<AdminUserListItem[]> {
      const parsedInput = userSearchInputSchema.parse(input);
      const response = await adminClient.searchUsers({
        search: {
          case: parsedInput.searchBy,
          value: parsedInput.query,
        },
      });

      return adminUsersListSchema.parse(response.users.map(mapAdminUser));
    },

    async activateAdminUser(userId: string): Promise<void> {
      await adminClient.activateUser({ userId });
    },

    async deactivateAdminUser(userId: string): Promise<void> {
      await adminClient.deactivateUser({ userId });
    },
  };
}

const adminUsersApi = createAdminUsersApi();

export const {
  activateAdminUser,
  deactivateAdminUser,
  getAllAdminUsers,
  searchUsers,
} = adminUsersApi;
