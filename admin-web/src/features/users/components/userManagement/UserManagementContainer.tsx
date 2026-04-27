"use client";

import { useUserActivationToggle, useUserSearch } from "@/features/users/hooks";
import type { AdminUserListItem } from "@/features/users/types";
import { UserManagementPresenter } from "./UserManagementPresenter";

function buildDepartmentLabel(user: AdminUserListItem): string {
  return user.departmentNames.length > 0
    ? user.departmentNames.join(" / ")
    : "-";
}

export function UserManagementContainer() {
  const userSearch = useUserSearch();
  const userActivationToggle = useUserActivationToggle();
  const rows = userSearch.users.map((user) => ({
    departmentLabel: buildDepartmentLabel(user),
    email: user.email,
    id: user.id,
    name: user.name,
    organizationName: user.organizationName,
    status: userActivationToggle.getActivationStatus(user.id),
  }));

  return (
    <UserManagementPresenter
      searchSection={{
        isFetching: userSearch.isFetching,
        onQueryChange: userSearch.onQueryChange,
        onSearchByChange: userSearch.onSearchByChange,
        onSearchSubmit: userSearch.onSearchSubmit,
        query: userSearch.query,
        searchBy: userSearch.searchBy,
      }}
      resultsSection={{
        errorMessage:
          userActivationToggle.activationErrorMessage ??
          userSearch.searchErrorMessage,
        isFetching: userSearch.isFetching,
        togglingActivationUserId: userActivationToggle.togglingActivationUserId,
        onRequestActivate: userActivationToggle.onRequestActivate,
        onRequestDeactivate: userActivationToggle.onRequestDeactivate,
        rows,
        searchState: userSearch.searchState,
      }}
      activationToggleDialog={{
        activationActionLabel: userActivationToggle.activationActionLabel,
        isActivationPending: userActivationToggle.isActivationPending,
        onActivationDialogOpenChange:
          userActivationToggle.onActivationDialogOpenChange,
        onConfirmActivationToggle:
          userActivationToggle.onConfirmActivationToggle,
        pendingActivation: userActivationToggle.pendingActivation,
      }}
    />
  );
}
