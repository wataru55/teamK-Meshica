import type { ServiceImpl } from "@connectrpc/connect";
import { afterEach, describe, expect, it } from "vitest";

import { createBackendUsersGateway } from "@/api/infra/users/backendUsers";
import { AdminService, type User } from "@/gen/public/admin/v1/admin_pb";
import { createAppConnectTransport } from "@/lib/connect";
import {
  createTestConnectServer,
  type TestConnectServer,
} from "@/test/createTestConnectServer";

type FakeAdminConnectServer = TestConnectServer & {
  users: User[];
};

type FakeUserInit = {
  departmentNames: { id: string; name: string; parentId?: string }[];
  email: string;
  id: string;
  isActive: boolean;
  name: string;
  organizationName: string;
};

function createFakeUser(init: FakeUserInit): User {
  return {
    departments: init.departmentNames.map((department) => ({
      id: department.id,
      name: department.name,
      organizationId: "org-1",
      parentId: department.parentId,
    })),
    email: init.email,
    id: init.id,
    isActive: init.isActive,
    name: init.name,
    organization: {
      name: init.organizationName,
      organizationId: "org-1",
    },
  } as User;
}

function createFakeAdminService(
  users: User[],
): Partial<ServiceImpl<typeof AdminService>> {
  return {
    activateUser: async (request) => {
      const targetUser = users.find((user) => user.id === request.userId);

      if (targetUser !== undefined) {
        targetUser.isActive = true;
      }

      return {};
    },

    deactivateUser: async (request) => {
      const targetUser = users.find((user) => user.id === request.userId);

      if (targetUser !== undefined) {
        targetUser.isActive = false;
      }

      return {};
    },

    getAllUsers: async () => ({
      users,
    }),

    searchUsers: async (request) => ({
      users: users.filter((user) => {
        if (request.search.case === "userId") {
          return user.id === request.search.value;
        }

        if (request.search.case === "email") {
          return user.email === request.search.value;
        }

        if (request.search.case === "name") {
          return user.name === request.search.value;
        }

        return false;
      }),
    }),
  };
}

async function createFakeAdminConnectServer(
  users: User[],
): Promise<FakeAdminConnectServer> {
  const server = await createTestConnectServer((router) => {
    router.service(AdminService, createFakeAdminService(users));
  });

  return {
    ...server,
    users,
  };
}

async function createTestGateway(users: User[]) {
  const server = await createFakeAdminConnectServer(users);
  openedServers.push(server);

  return {
    gateway: createBackendUsersGateway(
      "access-token",
      createAppConnectTransport({
        baseUrl: server.baseUrl,
      }),
    ),
    server,
  };
}

const openedServers: FakeAdminConnectServer[] = [];

afterEach(async () => {
  await Promise.all(openedServers.splice(0).map((server) => server.close()));
});

describe("createBackendUsersGateway", () => {
  it("[正常系] 実際のフェイクConnectRPCサーバーからユーザー一覧と検索結果を取得する", async () => {
    const { gateway } = await createTestGateway([
      createFakeUser({
        departmentNames: [
          { id: "parent", name: "CyberAgent" },
          { id: "child", name: "AI Shift", parentId: "parent" },
        ],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "Meshica",
      }),
      createFakeUser({
        departmentNames: [
          { id: "parent", name: "CyberAgent" },
          { id: "child", name: "AI Shift", parentId: "parent" },
        ],
        email: "meshica.hanako@example.com",
        id: "user-2",
        isActive: false,
        name: "飯河 花子",
        organizationName: "Meshica",
      }),
    ]);

    await expect(gateway.getAllUsers()).resolves.toEqual([
      {
        departmentNames: ["CyberAgent", "AI Shift"],
        email: "meshica.taro@example.com",
        id: "user-1",
        name: "飯河 太郎",
        organizationName: "Meshica",
      },
      {
        departmentNames: ["CyberAgent", "AI Shift"],
        email: "meshica.hanako@example.com",
        id: "user-2",
        name: "飯河 花子",
        organizationName: "Meshica",
      },
    ]);

    await expect(
      gateway.searchUsers({
        query: "user-1",
        searchBy: "userId",
      }),
    ).resolves.toEqual([
      {
        departmentNames: ["CyberAgent", "AI Shift"],
        email: "meshica.taro@example.com",
        id: "user-1",
        name: "飯河 太郎",
        organizationName: "Meshica",
      },
    ]);

    await expect(
      gateway.searchUsers({
        query: "meshica.hanako@example.com",
        searchBy: "email",
      }),
    ).resolves.toEqual([
      {
        departmentNames: ["CyberAgent", "AI Shift"],
        email: "meshica.hanako@example.com",
        id: "user-2",
        name: "飯河 花子",
        organizationName: "Meshica",
      },
    ]);
  });

  it("[正常系] 実際のフェイクConnectRPCサーバーにActivateとDeactivateを送信する", async () => {
    const { gateway, server } = await createTestGateway([
      createFakeUser({
        departmentNames: [],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "Meshica",
      }),
      createFakeUser({
        departmentNames: [],
        email: "meshica.hanako@example.com",
        id: "user-2",
        isActive: false,
        name: "飯河 花子",
        organizationName: "Meshica",
      }),
    ]);

    await gateway.deactivateUser("user-1");
    await gateway.activateUser("user-2");

    expect(server.users.map((user) => [user.id, user.isActive])).toEqual([
      ["user-1", false],
      ["user-2", true],
    ]);
  });
});
