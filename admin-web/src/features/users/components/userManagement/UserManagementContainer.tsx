"use client";

import { createStore } from "jotai";
import { useRef } from "react";
import { useUserActivationToggle, useUserSearch } from "@/features/users/hooks";
import type {
  ActionableUserStatus,
  AdminUserListItem,
  UserStatus,
} from "@/features/users/types";
import {
  type UserManagementActivationToggleDialogProps,
  UserManagementPresenter,
  type UserManagementResultsSectionProps,
  type UserManagementSearchSectionProps,
} from "./UserManagementPresenter";

function buildUserManagementResultsRows(
  users: AdminUserListItem[],
  getActivationStatus: (
    userId: string,
    baseStatus: ActionableUserStatus,
  ) => UserStatus,
) {
  return users.map((user) => {
    const baseStatus = user.isActive ? "active" : "inactive";

    return {
      departmentLabel:
        user.departmentNames.length > 0
          ? user.departmentNames.join(" / ")
          : "所属なし",
      email: user.email,
      id: user.id,
      name: user.name,
      organizationName: user.organizationName,
      status: getActivationStatus(user.id, baseStatus),
    };
  });
}

export function UserManagementContainer() {
  const storeRef = useRef<ReturnType<typeof createStore> | null>(null);

  if (storeRef.current === null) {
    storeRef.current = createStore();
  }

  const search = useUserSearch(storeRef.current);
  const activationToggle = useUserActivationToggle(storeRef.current);
  const rows = buildUserManagementResultsRows(
    search.users,
    activationToggle.getActivationStatus,
  );
  const resultsSectionProps = {
    errorMessage:
      activationToggle.activationErrorMessage ?? search.searchErrorMessage,
    isFetching: search.isFetching,
    togglingActivationUserId: activationToggle.togglingActivationUserId,
    onRequestActivate: activationToggle.onRequestActivate,
    onRequestDeactivate: activationToggle.onRequestDeactivate,
    rows,
    searchState: search.searchState,
  } satisfies UserManagementResultsSectionProps;
  const searchSectionProps = {
    isFetching: search.isFetching,
    onQueryChange: search.onQueryChange,
    onSearchByChange: search.onSearchByChange,
    onSearchSubmit: search.onSearchSubmit,
    query: search.query,
    searchBy: search.searchBy,
  } satisfies UserManagementSearchSectionProps;
  const activationToggleDialogProps = {
    activationActionLabel: activationToggle.activationActionLabel,
    isActivationPending: activationToggle.isActivationPending,
    onActivationDialogOpenChange: activationToggle.onActivationDialogOpenChange,
    onConfirmActivationToggle: activationToggle.onConfirmActivationToggle,
    pendingActivation: activationToggle.pendingActivation,
  } satisfies UserManagementActivationToggleDialogProps;

  return (
    <UserManagementPresenter
      activationToggleDialog={activationToggleDialogProps}
      resultsSection={resultsSectionProps}
      searchSection={searchSectionProps}
    />
  );
}
