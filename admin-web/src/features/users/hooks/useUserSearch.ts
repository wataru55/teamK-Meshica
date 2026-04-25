"use client";

import { useAtom } from "jotai";
import type { Store } from "jotai/vanilla/store";
import type * as React from "react";
import { useCallback, useEffect, useRef } from "react";

import { adminAuthStateAtom } from "@/features/auth/states";
import { applyAdminAuthErrorState } from "@/features/auth/utils";
import { getAllAdminUsers, searchUsers } from "@/features/users/api/adminUsers";
import {
  initialUserSearchStore,
  userSearchStateAtom,
} from "@/features/users/states";
import type {
  AdminUserListItem,
  SearchBy,
  UserSearchState,
} from "@/features/users/types";
import { searchBySchema, userSearchInputSchema } from "@/features/users/types";
import { getConnectErrorMessage } from "@/features/users/utils/getConnectErrorMessage";

const invalidSearchInputMessage = "検索条件が不正です。";

type ParsedUserSearchInput =
  | {
      query: string;
      searchState: UserSearchState;
      success: true;
    }
  | {
      errorMessage: string;
      success: false;
    };

async function fetchUsersBySearchState(
  searchState: UserSearchState,
): Promise<AdminUserListItem[]> {
  if (searchState.mode === "all") {
    return getAllAdminUsers();
  }

  return searchUsers({
    searchBy: searchState.searchBy,
    query: searchState.query,
  });
}

function parseUserSearchInput(
  searchBy: SearchBy,
  query: string,
): ParsedUserSearchInput {
  const parsedSearchInput = userSearchInputSchema.safeParse({
    searchBy,
    query,
  });

  if (!parsedSearchInput.success) {
    return {
      errorMessage:
        parsedSearchInput.error.issues[0]?.message ?? invalidSearchInputMessage,
      success: false,
    };
  }

  return {
    query: parsedSearchInput.data.query,
    searchState: {
      mode: "search",
      query: parsedSearchInput.data.query,
      searchBy: parsedSearchInput.data.searchBy,
    },
    success: true,
  };
}

function parseSearchByValue(value: string): SearchBy | null {
  const parsedSearchBy = searchBySchema.safeParse(value);

  if (!parsedSearchBy.success) {
    return null;
  }

  return parsedSearchBy.data;
}

export type UseUserSearchResult = {
  isFetching: boolean;
  onQueryChange: (value: string) => void;
  onSearchByChange: (value: string) => void;
  onSearchSubmit: (event: React.FormEvent<HTMLFormElement>) => Promise<void>;
  query: string;
  searchErrorMessage: string | null;
  searchBy: SearchBy;
  searchState: UserSearchState;
  users: AdminUserListItem[];
};

export function useUserSearch(store?: Store): UseUserSearchResult {
  const [searchStore, setSearchStore] = useAtom(userSearchStateAtom, { store });
  const [, setAdminAuthState] = useAtom(adminAuthStateAtom, { store });
  const requestIdRef = useRef(0);

  const runUsersQuery = useCallback(
    async (nextSearchState: UserSearchState) => {
      const requestId = requestIdRef.current + 1;
      requestIdRef.current = requestId;
      setSearchStore((current) => ({
        ...current,
        isFetching: true,
        searchErrorMessage: null,
      }));

      try {
        const nextUsers = await fetchUsersBySearchState(nextSearchState);

        if (requestId !== requestIdRef.current) {
          return;
        }

        setSearchStore((current) => ({
          ...current,
          isFetching: false,
          searchState: nextSearchState,
          users: nextUsers,
        }));
      } catch (error) {
        if (requestId !== requestIdRef.current) {
          return;
        }

        applyAdminAuthErrorState(error, setAdminAuthState);
        setSearchStore((current) => ({
          ...current,
          isFetching: false,
          searchErrorMessage: getConnectErrorMessage(error),
        }));
      }
    },
    [setAdminAuthState, setSearchStore],
  );

  useEffect(() => {
    setSearchStore(initialUserSearchStore);
    void runUsersQuery(initialUserSearchStore.searchState);
  }, [runUsersQuery, setSearchStore]);

  const onSearchSubmit = useCallback(
    async (event: React.FormEvent<HTMLFormElement>) => {
      event.preventDefault();

      const parsedSearchInput = parseUserSearchInput(
        searchStore.searchBy,
        searchStore.query,
      );

      if (!parsedSearchInput.success) {
        setSearchStore((current) => ({
          ...current,
          searchErrorMessage: parsedSearchInput.errorMessage,
        }));
        return;
      }

      setSearchStore((current) => ({
        ...current,
        query: parsedSearchInput.query,
      }));
      await runUsersQuery(parsedSearchInput.searchState);
    },
    [runUsersQuery, searchStore.query, searchStore.searchBy, setSearchStore],
  );

  const onQueryChange = useCallback(
    (value: string) => {
      setSearchStore((current) => ({
        ...current,
        query: value,
      }));
    },
    [setSearchStore],
  );

  const onSearchByChange = useCallback(
    (value: string) => {
      const nextSearchBy = parseSearchByValue(value);

      if (nextSearchBy === null) {
        return;
      }

      setSearchStore((current) => ({
        ...current,
        searchBy: nextSearchBy,
      }));
    },
    [setSearchStore],
  );

  return {
    isFetching: searchStore.isFetching,
    onQueryChange,
    onSearchByChange,
    onSearchSubmit,
    query: searchStore.query,
    searchErrorMessage: searchStore.searchErrorMessage,
    searchBy: searchStore.searchBy,
    searchState: searchStore.searchState,
    users: searchStore.users,
  };
}
