import { describe, expect, it, vi } from "vitest";

import { UsersInputError } from "@/api/domain/users/models/errors";
import type { UserListItem } from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";

import { SearchUsersUseCase } from "./searchUsers";

const users = [
  {
    departmentNames: ["CyberAgent"],
    email: "meshica.taro@example.com",
    id: "user-1",
    isActive: true,
    name: "飯河 太郎",
    organizationName: "Meshica",
  },
] satisfies UserListItem[];

function createUsersGateway(): UsersGateway {
  return {
    activateUser: vi
      .fn<UsersGateway["activateUser"]>()
      .mockResolvedValue(undefined),
    deactivateUser: vi
      .fn<UsersGateway["deactivateUser"]>()
      .mockResolvedValue(undefined),
    getAllUsers: vi.fn<UsersGateway["getAllUsers"]>().mockResolvedValue([]),
    searchUsers: vi.fn<UsersGateway["searchUsers"]>().mockResolvedValue(users),
  };
}

describe("SearchUsersUseCase", () => {
  it("[正常系] 検索条件を正規化してusersGatewayへ渡す", async () => {
    const usersGateway = createUsersGateway();
    const useCase = new SearchUsersUseCase(usersGateway);

    await expect(
      useCase.execute({
        query: "  meshica.taro@example.com  ",
        searchBy: "email",
      }),
    ).resolves.toEqual({ users });
    expect(usersGateway.searchUsers).toHaveBeenCalledWith({
      query: "meshica.taro@example.com",
      searchBy: "email",
    });
  });

  it("[異常系] 検索条件が不正な場合はUsersInputErrorを返す", async () => {
    const usersGateway = createUsersGateway();
    const useCase = new SearchUsersUseCase(usersGateway);

    await expect(
      useCase.execute({
        query: "not-an-email",
        searchBy: "email",
      }),
    ).rejects.toMatchObject({
      message: "email の形式が正しくありません。",
      name: UsersInputError.name,
    });
    expect(usersGateway.searchUsers).not.toHaveBeenCalled();
  });
});
