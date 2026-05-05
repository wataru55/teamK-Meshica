import { act, renderHook, waitFor } from "@testing-library/react";
import { createStore } from "jotai";
import type * as React from "react";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/features/users/api/adminUsers", () => ({
  getAllAdminUsers: vi.fn(),
  searchUsers: vi.fn(),
}));

import { getAllAdminUsers, searchUsers } from "@/features/users/api/adminUsers";
import { useUserSearch } from "./useUserSearch";

function createSubmitEvent(): React.FormEvent<HTMLFormElement> {
  return {
    preventDefault: vi.fn(),
  } as unknown as React.FormEvent<HTMLFormElement>;
}

describe("useUserSearch", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    vi.mocked(getAllAdminUsers).mockResolvedValue([]);
    vi.mocked(searchUsers).mockResolvedValue([]);
  });

  it("[正常系] 初回マウント時に全ユーザー一覧を取得する", async () => {
    vi.mocked(getAllAdminUsers).mockResolvedValue([
      {
        departmentNames: ["CyberAgent"],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "Meshica",
      },
      {
        departmentNames: ["CyberAgent"],
        email: "meshica.hanako@example.com",
        id: "user-2",
        isActive: false,
        name: "飯河 花子",
        organizationName: "Meshica",
      },
    ]);

    const store = createStore();
    const { result } = renderHook(() => useUserSearch(store));

    await waitFor(() => {
      expect(result.current.searchState).toEqual({ mode: "all" });
      expect(result.current.users).toEqual([
        {
          departmentNames: ["CyberAgent"],
          email: "meshica.taro@example.com",
          id: "user-1",
          isActive: true,
          name: "飯河 太郎",
          organizationName: "Meshica",
        },
        {
          departmentNames: ["CyberAgent"],
          email: "meshica.hanako@example.com",
          id: "user-2",
          isActive: false,
          name: "飯河 花子",
          organizationName: "Meshica",
        },
      ]);
    });
  });

  it("[正常系] 名前で検索を実行する", async () => {
    vi.mocked(searchUsers).mockResolvedValue([
      {
        departmentNames: ["CyberAgent", "AI Shift"],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "Meshica",
      },
    ]);

    const store = createStore();
    const { result } = renderHook(() => useUserSearch(store));

    await waitFor(() => {
      expect(vi.mocked(getAllAdminUsers)).toHaveBeenCalled();
    });

    act(() => {
      result.current.onSearchByChange("name");
      result.current.onQueryChange(" 飯河 太郎  ");
    });

    await act(async () => {
      await result.current.onSearchSubmit(createSubmitEvent());
    });

    await waitFor(() => {
      expect(vi.mocked(searchUsers)).toHaveBeenCalledWith({
        query: "飯河 太郎",
        searchBy: "name",
      });
      expect(result.current.searchState).toEqual({
        mode: "search",
        query: "飯河 太郎",
        searchBy: "name",
      });
      expect(result.current.users).toEqual([
        {
          departmentNames: ["CyberAgent", "AI Shift"],
          email: "meshica.taro@example.com",
          id: "user-1",
          isActive: true,
          name: "飯河 太郎",
          organizationName: "Meshica",
        },
      ]);
    });
  });

  it("[正常系] userIdで検索を実行する", async () => {
    vi.mocked(searchUsers).mockResolvedValue([
      {
        departmentNames: ["CyberAgent"],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "Meshica",
      },
    ]);

    const store = createStore();
    const { result } = renderHook(() => useUserSearch(store));

    await waitFor(() => {
      expect(vi.mocked(getAllAdminUsers)).toHaveBeenCalled();
    });

    act(() => {
      result.current.onSearchByChange("userId");
      result.current.onQueryChange("  user-1  ");
    });

    await act(async () => {
      await result.current.onSearchSubmit(createSubmitEvent());
    });

    await waitFor(() => {
      expect(vi.mocked(searchUsers)).toHaveBeenCalledWith({
        query: "user-1",
        searchBy: "userId",
      });
      expect(result.current.searchState).toEqual({
        mode: "search",
        query: "user-1",
        searchBy: "userId",
      });
    });
  });

  it("[正常系] メールアドレスで検索を実行する", async () => {
    vi.mocked(searchUsers).mockResolvedValue([
      {
        departmentNames: ["CyberAgent", "AI Shift"],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "Meshica",
      },
    ]);

    const store = createStore();
    const { result } = renderHook(() => useUserSearch(store));

    await waitFor(() => {
      expect(vi.mocked(getAllAdminUsers)).toHaveBeenCalled();
    });

    act(() => {
      result.current.onSearchByChange("email");
      result.current.onQueryChange("  meshica.taro@example.com  ");
    });

    await act(async () => {
      await result.current.onSearchSubmit(createSubmitEvent());
    });

    await waitFor(() => {
      expect(vi.mocked(searchUsers)).toHaveBeenCalledWith({
        query: "meshica.taro@example.com",
        searchBy: "email",
      });
      expect(result.current.searchState).toEqual({
        mode: "search",
        query: "meshica.taro@example.com",
        searchBy: "email",
      });
      expect(result.current.users).toEqual([
        {
          departmentNames: ["CyberAgent", "AI Shift"],
          email: "meshica.taro@example.com",
          id: "user-1",
          isActive: true,
          name: "飯河 太郎",
          organizationName: "Meshica",
        },
      ]);
    });
  });
});
