import { act, renderHook } from "@testing-library/react";
import { createStore } from "jotai";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/features/users/api/adminUsers", () => ({
  activateAdminUser: vi.fn(),
  deactivateAdminUser: vi.fn(),
}));

import {
  activateAdminUser,
  deactivateAdminUser,
} from "@/features/users/api/adminUsers";
import { useUserActivationToggle } from "./useUserActivationToggle";

const activationTargetUser = {
  id: "user-1",
  name: "飯河 太郎",
} as const;

const deactivationTargetUser = {
  id: "user-2",
  name: "飯河 花子",
} as const;

describe("useUserActivationToggle", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("[正常系] ユーザーをActivateする", async () => {
    const store = createStore();
    const { result } = renderHook(() => useUserActivationToggle(store));

    act(() => {
      result.current.onRequestActivate(activationTargetUser);
    });

    expect(result.current.activationActionLabel).toBe("Activate");
    expect(result.current.pendingActivation).toEqual({
      nextStatus: "active",
      userId: "user-1",
      userName: "飯河 太郎",
    });

    await act(async () => {
      await result.current.onConfirmActivationToggle();
    });

    expect(vi.mocked(activateAdminUser)).toHaveBeenCalledWith("user-1");
    expect(result.current.pendingActivation).toBeNull();
    expect(result.current.getActivationStatus("user-1", "inactive")).toBe(
      "active",
    );
    expect(result.current.isActivationPending).toBe(false);
    expect(result.current.togglingActivationUserId).toBeNull();
  });

  it("[正常系] ユーザーをDeactivateする", async () => {
    const store = createStore();
    const { result } = renderHook(() => useUserActivationToggle(store));

    act(() => {
      result.current.onRequestDeactivate(deactivationTargetUser);
    });

    expect(result.current.activationActionLabel).toBe("Deactivate");
    expect(result.current.pendingActivation).toEqual({
      nextStatus: "inactive",
      userId: "user-2",
      userName: "飯河 花子",
    });

    await act(async () => {
      await result.current.onConfirmActivationToggle();
    });

    expect(vi.mocked(deactivateAdminUser)).toHaveBeenCalledWith("user-2");
    expect(result.current.pendingActivation).toBeNull();
    expect(result.current.getActivationStatus("user-2", "active")).toBe(
      "inactive",
    );
    expect(result.current.isActivationPending).toBe(false);
    expect(result.current.togglingActivationUserId).toBeNull();
  });

  it("[正常系] ダイアログでキャンセルした場合はActivateをキャンセルする", () => {
    const store = createStore();
    const { result } = renderHook(() => useUserActivationToggle(store));

    act(() => {
      result.current.onRequestActivate(activationTargetUser);
    });

    expect(result.current.pendingActivation).not.toBeNull();

    act(() => {
      result.current.onActivationDialogOpenChange(false);
    });

    expect(result.current.pendingActivation).toBeNull();
    expect(result.current.getActivationStatus("user-1", "inactive")).toBe(
      "inactive",
    );
    expect(vi.mocked(activateAdminUser)).not.toHaveBeenCalled();
    expect(vi.mocked(deactivateAdminUser)).not.toHaveBeenCalled();
  });

  it("[正常系] activation override がない場合はDB由来の状態を返す", () => {
    const store = createStore();
    const { result } = renderHook(() => useUserActivationToggle(store));

    expect(result.current.getActivationStatus("user-1", "active")).toBe(
      "active",
    );
    expect(result.current.getActivationStatus("user-2", "inactive")).toBe(
      "inactive",
    );
  });
});
