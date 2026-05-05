import { render, screen } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";

import type {
  UseUserActivationToggleResult,
  UseUserSearchResult,
} from "@/features/users/hooks";
import type { UserManagementPresenterProps } from "./UserManagementPresenter";

const useUserSearchMock = vi.hoisted(() => vi.fn());
const useUserActivationToggleMock = vi.hoisted(() => vi.fn());
const userManagementPresenterSpy = vi.hoisted(() => vi.fn());

vi.mock("@/features/users/hooks", () => ({
  useUserActivationToggle: (...args: unknown[]) =>
    useUserActivationToggleMock(...args),
  useUserSearch: (...args: unknown[]) => useUserSearchMock(...args),
}));

vi.mock("./UserManagementPresenter", () => ({
  UserManagementPresenter: (props: UserManagementPresenterProps) => {
    userManagementPresenterSpy(props);

    return <div data-testid="user-management-presenter" />;
  },
}));

import { UserManagementContainer } from "./UserManagementContainer";

describe("UserManagementContainer", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("[正常系] Presenterに検索条件と検索結果を組み立てて渡す", () => {
    const searchResult = {
      isFetching: false,
      onQueryChange: vi.fn(),
      onSearchByChange: vi.fn(),
      onSearchSubmit: vi.fn(),
      query: "飯河 太郎",
      searchBy: "name",
      searchErrorMessage: "検索エラー",
      searchState: {
        mode: "search",
        query: "飯河 太郎",
        searchBy: "name",
      },
      users: [
        {
          departmentNames: ["CyberAgent", "AI Shift"],
          email: "meshica.taro@example.com",
          id: "user-1",
          isActive: true,
          name: "飯河 太郎",
          organizationName: "Meshica",
        },
        {
          departmentNames: [],
          email: "meshica.hanako@example.com",
          id: "user-2",
          isActive: false,
          name: "飯河 花子",
          organizationName: "Meshica",
        },
      ],
    } satisfies UseUserSearchResult;
    const activationToggleResult = {
      activationActionLabel: "Deactivate",
      activationErrorMessage: null,
      getActivationStatus: (userId, baseStatus) =>
        userId === "user-1" ? "active" : baseStatus,
      isActivationPending: false,
      onActivationDialogOpenChange: vi.fn(),
      onConfirmActivationToggle: vi.fn(),
      onRequestActivate: vi.fn(),
      onRequestDeactivate: vi.fn(),
      pendingActivation: null,
      togglingActivationUserId: "user-1",
    } satisfies UseUserActivationToggleResult;

    useUserSearchMock.mockReturnValue(searchResult);
    useUserActivationToggleMock.mockReturnValue(activationToggleResult);

    render(<UserManagementContainer />);

    expect(screen.getByTestId("user-management-presenter")).toBeTruthy();

    const searchStore = useUserSearchMock.mock.calls[0]?.[0];
    const activationStore = useUserActivationToggleMock.mock.calls[0]?.[0];

    expect(searchStore).toBeDefined();
    expect(searchStore).toBe(activationStore);

    const presenterProps = userManagementPresenterSpy.mock
      .calls[0]?.[0] as UserManagementPresenterProps;

    expect(presenterProps.searchSection).toEqual({
      isFetching: false,
      onQueryChange: searchResult.onQueryChange,
      onSearchByChange: searchResult.onSearchByChange,
      onSearchSubmit: searchResult.onSearchSubmit,
      query: "飯河 太郎",
      searchBy: "name",
    });
    expect(presenterProps.resultsSection).toEqual({
      errorMessage: "検索エラー",
      isFetching: false,
      onRequestActivate: activationToggleResult.onRequestActivate,
      onRequestDeactivate: activationToggleResult.onRequestDeactivate,
      rows: [
        {
          departmentLabel: "CyberAgent / AI Shift",
          email: "meshica.taro@example.com",
          id: "user-1",
          name: "飯河 太郎",
          organizationName: "Meshica",
          status: "active",
        },
        {
          departmentLabel: "所属なし",
          email: "meshica.hanako@example.com",
          id: "user-2",
          name: "飯河 花子",
          organizationName: "Meshica",
          status: "inactive",
        },
      ],
      searchState: {
        mode: "search",
        query: "飯河 太郎",
        searchBy: "name",
      },
      togglingActivationUserId: "user-1",
    });
    expect(presenterProps.activationToggleDialog).toEqual({
      activationActionLabel: "Deactivate",
      isActivationPending: false,
      onActivationDialogOpenChange:
        activationToggleResult.onActivationDialogOpenChange,
      onConfirmActivationToggle:
        activationToggleResult.onConfirmActivationToggle,
      pendingActivation: null,
    });
  });

  it("[正常系] activationErrorMessageがある場合は検索エラーより優先する", () => {
    useUserSearchMock.mockReturnValue({
      isFetching: false,
      onQueryChange: vi.fn(),
      onSearchByChange: vi.fn(),
      onSearchSubmit: vi.fn(),
      query: "",
      searchBy: "email",
      searchErrorMessage: "検索エラー",
      searchState: { mode: "all" },
      users: [],
    } satisfies UseUserSearchResult);
    useUserActivationToggleMock.mockReturnValue({
      activationActionLabel: "Activate",
      activationErrorMessage: "活性化エラー",
      getActivationStatus: (_userId, baseStatus) => baseStatus,
      isActivationPending: false,
      onActivationDialogOpenChange: vi.fn(),
      onConfirmActivationToggle: vi.fn(),
      onRequestActivate: vi.fn(),
      onRequestDeactivate: vi.fn(),
      pendingActivation: null,
      togglingActivationUserId: null,
    } satisfies UseUserActivationToggleResult);

    render(<UserManagementContainer />);

    const presenterProps = userManagementPresenterSpy.mock
      .calls[0]?.[0] as UserManagementPresenterProps;

    expect(presenterProps.resultsSection.errorMessage).toBe("活性化エラー");
  });
});
