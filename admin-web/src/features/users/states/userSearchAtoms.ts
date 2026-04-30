import { atom } from "jotai";

import type {
  AdminUserListItem,
  SearchBy,
  UserSearchState,
} from "@/features/users/types";

type UserSearchStore = {
  isFetching: boolean;
  query: string;
  searchErrorMessage: string | null;
  searchBy: SearchBy;
  searchState: UserSearchState;
  users: AdminUserListItem[];
};

const initialUserSearchState: UserSearchState = {
  mode: "all",
};

export const initialUserSearchStore: UserSearchStore = {
  isFetching: true,
  query: "",
  searchErrorMessage: null,
  searchBy: "email",
  searchState: initialUserSearchState,
  users: [],
};

export const userSearchStateAtom = atom<UserSearchStore>(
  initialUserSearchStore,
);
