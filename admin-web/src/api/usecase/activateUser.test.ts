import { describe, expect, it, vi } from "vitest";

import { UsersInputError } from "@/api/domain/users/models/errors";
import type { UsersGateway } from "@/api/domain/users/services/ports";

import { ActivateUserUseCase } from "./activateUser";

function createUsersGateway(): UsersGateway {
  return {
    activateUser: vi
      .fn<UsersGateway["activateUser"]>()
      .mockResolvedValue(undefined),
    deactivateUser: vi
      .fn<UsersGateway["deactivateUser"]>()
      .mockResolvedValue(undefined),
    getAllUsers: vi.fn<UsersGateway["getAllUsers"]>().mockResolvedValue([]),
    searchUsers: vi.fn<UsersGateway["searchUsers"]>().mockResolvedValue([]),
  };
}

describe("ActivateUserUseCase", () => {
  it("[正常系] userIdをパースしてactivateUserへ渡す", async () => {
    const usersGateway = createUsersGateway();
    const useCase = new ActivateUserUseCase(usersGateway);

    await useCase.execute({ userId: "  user-1  " });

    expect(usersGateway.activateUser).toHaveBeenCalledWith("user-1");
  });

  it("[異常系] userIdが不正な場合はUsersInputErrorを返す", async () => {
    const usersGateway = createUsersGateway();
    const useCase = new ActivateUserUseCase(usersGateway);

    await expect(useCase.execute({ userId: "   " })).rejects.toMatchObject({
      message: "userId が不正です。",
      name: UsersInputError.name,
    });
    expect(usersGateway.activateUser).not.toHaveBeenCalled();
  });
});
