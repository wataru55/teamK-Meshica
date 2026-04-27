import { Code, ConnectError } from "@connectrpc/connect";
import { describe, expect, it, vi } from "vitest";

import { applyAdminAuthErrorState } from "./authStateErrors";

describe("applyAdminAuthErrorState", () => {
  it("[正常系] PermissionDeniedは権限なし状態へ遷移する", () => {
    const setAdminAuthState = vi.fn();

    expect(
      applyAdminAuthErrorState(
        new ConnectError("denied", Code.PermissionDenied),
        setAdminAuthState,
      ),
    ).toBe(true);

    expect(setAdminAuthState).toHaveBeenCalledWith({
      status: "notAuthorized",
      reason: "この管理画面を利用する権限がありません。",
    });
  });

  it("[正常系] Unauthenticatedはセッションを破棄して未ログイン状態へ遷移する", () => {
    const setAdminAuthState = vi.fn();

    expect(
      applyAdminAuthErrorState(
        new ConnectError("unauthenticated", Code.Unauthenticated),
        setAdminAuthState,
      ),
    ).toBe(true);

    expect(setAdminAuthState).toHaveBeenCalledWith({ status: "signedOut" });
  });

  it("[正常系] 認証認可以外のエラーはauth stateを変更しない", () => {
    const setAdminAuthState = vi.fn();

    expect(
      applyAdminAuthErrorState(new Error("failed"), setAdminAuthState),
    ).toBe(false);
    expect(setAdminAuthState).not.toHaveBeenCalled();
  });
});
