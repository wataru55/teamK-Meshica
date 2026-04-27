import { UsersInputError } from "@/api/domain/users/models/errors";
import { userIdSchema } from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";

export class ActivateUserUseCase {
  readonly #usersGateway: UsersGateway;

  constructor(usersGateway: UsersGateway) {
    this.#usersGateway = usersGateway;
  }

  async execute(input: { userId: unknown }): Promise<void> {
    const parsedUserId = userIdSchema.safeParse(input.userId);
    if (!parsedUserId.success) {
      throw new UsersInputError("userId が不正です。");
    }

    await this.#usersGateway.activateUser(parsedUserId.data);
  }
}
