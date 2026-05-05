import { describe, expect, it, vi } from "vitest";

import type { UserListItem } from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";

import { ListUsersUseCase } from "./listUsers";

const users = [
  {
    departmentNames: ["CyberAgent", "AI Shift"],
    email: "meshica.taro@example.com",
    id: "user-1",
    isActive: true,
    name: "飯河 太郎",
    organizationName: "Meshica",
  },
] satisfies UserListItem[];

describe("ListUsersUseCase", () => {
  it("[正常系] ユーザー一覧の取得結果を返す", async () => {
    const usersGateway = {
      activateUser: vi
        .fn<UsersGateway["activateUser"]>()
        .mockResolvedValue(undefined),
      deactivateUser: vi
        .fn<UsersGateway["deactivateUser"]>()
        .mockResolvedValue(undefined),
      getAllUsers: vi
        .fn<UsersGateway["getAllUsers"]>()
        .mockResolvedValue(users),
      searchUsers: vi.fn<UsersGateway["searchUsers"]>().mockResolvedValue([]),
    } satisfies UsersGateway;
    const useCase = new ListUsersUseCase(usersGateway);

    await expect(useCase.execute()).resolves.toEqual({ users });
    expect(usersGateway.getAllUsers).toHaveBeenCalledOnce();
  });
});
