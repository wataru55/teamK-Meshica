import { UsersInputError } from "@/api/domain/users/models/errors";
import {
  type UserListItem,
  userSearchInputSchema,
} from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";

export class SearchUsersUseCase {
  readonly #usersGateway: UsersGateway;

  constructor(usersGateway: UsersGateway) {
    this.#usersGateway = usersGateway;
  }

  async execute(input: unknown): Promise<{ users: UserListItem[] }> {
    const parsedInput = userSearchInputSchema.safeParse(input);
    if (!parsedInput.success) {
      throw new UsersInputError(
        parsedInput.error.issues[0]?.message ?? "検索条件が不正です。",
      );
    }

    return {
      users: await this.#usersGateway.searchUsers(parsedInput.data),
    };
  }
}
