import { createClient, type Transport } from "@connectrpc/connect";

import {
  type UserSearchInput,
  usersListItemSchema,
} from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";
import { createBackendConnectTransport } from "@/api/infra/connect/backendConnect";
import {
  AdminService,
  type Department,
  type User,
} from "@/gen/public/admin/v1/admin_pb";

function hasDepartmentCycle(
  departmentId: string,
  departmentById: ReadonlyMap<string, Department>,
  activeDepartmentIds: Set<string>,
  resolvedDepartmentIds: Set<string>,
): boolean {
  if (resolvedDepartmentIds.has(departmentId)) {
    return false;
  }

  const department = departmentById.get(departmentId);
  if (department === undefined) {
    return false;
  }

  if (activeDepartmentIds.has(departmentId)) {
    return true;
  }

  activeDepartmentIds.add(departmentId);
  const hasCycle =
    department.parentId !== undefined
      ? hasDepartmentCycle(
          department.parentId,
          departmentById,
          activeDepartmentIds,
          resolvedDepartmentIds,
        )
      : false;
  activeDepartmentIds.delete(departmentId);

  if (!hasCycle) {
    resolvedDepartmentIds.add(departmentId);
  }

  return hasCycle;
}

function buildDepartmentChainIds(
  departmentId: string,
  departmentById: ReadonlyMap<string, Department>,
  activeChainIds: Set<string>,
  chainCache: Map<string, string[]>,
): string[] {
  const cachedChainIds = chainCache.get(departmentId);
  if (cachedChainIds !== undefined) {
    return cachedChainIds;
  }

  const department = departmentById.get(departmentId);
  if (department === undefined || activeChainIds.has(departmentId)) {
    return [];
  }

  activeChainIds.add(departmentId);
  const parentChainIds =
    department.parentId !== undefined
      ? buildDepartmentChainIds(
          department.parentId,
          departmentById,
          activeChainIds,
          chainCache,
        )
      : [];
  const chainIds = [...parentChainIds, departmentId];
  activeChainIds.delete(departmentId);
  chainCache.set(departmentId, chainIds);

  return chainIds;
}

function buildDepartmentNames(departments: Department[]): string[] {
  const departmentById = new Map(
    departments.map((department) => [department.id, department]),
  );

  for (const department of departments) {
    if (
      hasDepartmentCycle(
        department.id,
        departmentById,
        new Set<string>(),
        new Set<string>(),
      )
    ) {
      return [];
    }
  }

  const parentDepartmentIds = new Set(
    departments.flatMap((department) =>
      department.parentId !== undefined ? [department.parentId] : [],
    ),
  );
  const leafDepartments = departments.filter(
    (department) => !parentDepartmentIds.has(department.id),
  );
  const targetDepartments =
    leafDepartments.length > 0 ? leafDepartments : departments;
  const chainCache = new Map<string, string[]>();
  const seenDepartmentIds = new Set<string>();
  const orderedDepartmentNames: string[] = [];

  for (const department of targetDepartments) {
    const chainIds = buildDepartmentChainIds(
      department.id,
      departmentById,
      new Set<string>(),
      chainCache,
    );

    for (const chainId of chainIds) {
      if (seenDepartmentIds.has(chainId)) {
        continue;
      }

      const chainedDepartment = departmentById.get(chainId);
      if (chainedDepartment === undefined) {
        continue;
      }

      seenDepartmentIds.add(chainId);
      orderedDepartmentNames.push(chainedDepartment.name);
    }
  }

  return orderedDepartmentNames;
}

function mapUser(user: User) {
  return usersListItemSchema.parse({
    departmentNames: buildDepartmentNames(user.departments),
    email: user.email,
    id: user.id,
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
      await client.activateUser({ userId }, { headers });
    },

    async deactivateUser(userId) {
      await client.deactivateUser({ userId }, { headers });
    },

    async getAllUsers() {
      const response = await client.getAllUsers({}, { headers });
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
