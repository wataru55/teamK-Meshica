import { atom } from "jotai";

import type {
  AdminUserListItem,
  SearchBy,
  UserSearchState,
} from "@/features/users/types";

type UserSearchStore = {
  isFetching: boolean;
  query: string;
  searchBy: SearchBy;
  searchErrorMessage: string | null;
  searchState: UserSearchState;
  users: AdminUserListItem[];
};

export const initialUserSearchStore: UserSearchStore = {
  isFetching: false,
  query: "",
  searchBy: "email",
  searchErrorMessage: null,
  searchState: {
    mode: "all",
  },
  users: [],
};

export const userSearchStateAtom = atom<UserSearchStore>(
  initialUserSearchStore,
);
