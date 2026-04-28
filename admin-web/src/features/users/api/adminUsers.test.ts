import { beforeEach, describe, expect, it, vi } from "vitest";

const mockedAdminClient = vi.hoisted(() => ({
  activateUser: vi.fn(),
  deactivateUser: vi.fn(),
  getAllUsers: vi.fn(),
  searchUsers: vi.fn(),
}));

vi.mock("@connectrpc/connect", () => ({
  createClient: vi.fn(() => mockedAdminClient),
}));

vi.mock("@/lib/connect", () => ({
  connectTransport: {},
}));

import {
  activateAdminUser,
  deactivateAdminUser,
  getAllAdminUsers,
  searchUsers,
} from "./adminUsers";

describe("getAllAdminUsers", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("[正常系] getAllUsersを実行した結果をAdminUserListItemの配列に変換する", async () => {
    mockedAdminClient.getAllUsers.mockResolvedValue({
      users: [
        {
          departments: [
            { id: "parent", name: "CyberAgent" },
            { id: "child", name: "AI Shift", parentId: "parent" },
          ],
          email: "meshica.taro@example.com",
          id: "user-1",
          name: "飯河 太郎",
          organization: { name: "Meshica" },
        },
      ],
    });

    await expect(getAllAdminUsers()).resolves.toEqual([
      {
        departmentNames: ["CyberAgent", "AI Shift"],
        email: "meshica.taro@example.com",
        id: "user-1",
        name: "飯河 太郎",
        organizationName: "Meshica",
      },
    ]);
  });
});

describe("searchUsers", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("[正常系] UserSearchInputをConnectRPCのスキーマに変換してsearchUsersを呼び出す", async () => {
    mockedAdminClient.searchUsers.mockResolvedValue({ users: [] });

    await searchUsers({
      query: "飯河 太郎",
      searchBy: "name",
    });

    expect(mockedAdminClient.searchUsers).toHaveBeenCalledWith({
      search: {
        case: "name",
        value: "飯河 太郎",
      },
    });
  });
});

describe("activateAdminUser / deactivateAdminUser", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("[正常系] ActivateとDeactivateを呼び出す", async () => {
    await activateAdminUser("user-1");
    await deactivateAdminUser("user-2");

    expect(mockedAdminClient.activateUser).toHaveBeenCalledWith({
      userId: "user-1",
    });
    expect(mockedAdminClient.deactivateUser).toHaveBeenCalledWith({
      userId: "user-2",
    });
  });
});
