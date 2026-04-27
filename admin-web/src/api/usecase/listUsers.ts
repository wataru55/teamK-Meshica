import type { UserListItem } from "@/api/domain/users/models/user";
import type { UsersGateway } from "@/api/domain/users/services/ports";

export class ListUsersUseCase {
  readonly #usersGateway: UsersGateway;

  constructor(usersGateway: UsersGateway) {
    this.#usersGateway = usersGateway;
  }

  async execute(): Promise<{ users: UserListItem[] }> {
    return {
      users: await this.#usersGateway.getAllUsers(),
    };
  }
}
