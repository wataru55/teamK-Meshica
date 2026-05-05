import { cleanup, render, screen, within } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import type { UserManagementPresenterProps } from "./UserManagementPresenter";
import { UserManagementPresenter } from "./UserManagementPresenter";

function buildProps(
  rowStatus: "active" | "inactive" | "unknown",
): UserManagementPresenterProps {
  return {
    activationToggleDialog: {
      activationActionLabel: "Deactivate",
      isActivationPending: false,
      onActivationDialogOpenChange: vi.fn(),
      onConfirmActivationToggle: vi.fn(),
      pendingActivation: null,
    },
    resultsSection: {
      errorMessage: null,
      isFetching: false,
      onRequestActivate: vi.fn(),
      onRequestDeactivate: vi.fn(),
      rows: [
        {
          departmentLabel: "所属なし",
          email: "taro@example.com",
          id: "user-1",
          name: "田中 太郎",
          organizationName: "サイバーエージェント",
          status: rowStatus,
        },
      ],
      searchState: { mode: "all" },
      togglingActivationUserId: null,
    },
    searchSection: {
      isFetching: false,
      onQueryChange: vi.fn(),
      onSearchByChange: vi.fn(),
      onSearchSubmit: vi.fn(),
      query: "",
      searchBy: "email",
    },
  };
}

function userRow() {
  return screen.getByRole("row", { name: /田中 太郎/ });
}

describe("UserManagementPresenter", () => {
  afterEach(() => {
    cleanup();
  });

  it("[正常系] active user にはDeactivateのみ表示する", () => {
    render(<UserManagementPresenter {...buildProps("active")} />);

    const row = within(userRow());
    expect(row.getByText("Active")).toBeTruthy();
    expect(row.getByRole("button", { name: /Deactivate/ })).toBeTruthy();
    expect(row.queryByRole("button", { name: /Activate/ })).toBeNull();
  });

  it("[正常系] inactive user にはActivateのみ表示する", () => {
    render(<UserManagementPresenter {...buildProps("inactive")} />);

    const row = within(userRow());
    expect(row.getByText("Inactive")).toBeTruthy();
    expect(row.getByRole("button", { name: /Activate/ })).toBeTruthy();
    expect(row.queryByRole("button", { name: /Deactivate/ })).toBeNull();
  });

  it("[正常系] unknown user には操作ボタンを表示しない", () => {
    render(<UserManagementPresenter {...buildProps("unknown")} />);

    const row = within(userRow());
    expect(row.getByText("Unknown")).toBeTruthy();
    expect(row.queryByRole("button", { name: /Activate/ })).toBeNull();
    expect(row.queryByRole("button", { name: /Deactivate/ })).toBeNull();
  });
});
