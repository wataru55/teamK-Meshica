import type { UserListItem, UserSearchInput } from "../models/user";

export type UsersGateway = {
  activateUser: (userId: string) => Promise<void>;
  deactivateUser: (userId: string) => Promise<void>;
  getAllUsers: () => Promise<UserListItem[]>;
  searchUsers: (input: UserSearchInput) => Promise<UserListItem[]>;
};
