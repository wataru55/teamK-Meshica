import type { AdminAuthState } from "@/features/auth/types";
import {
  resolveAdminAuthErrorCode,
  resolveAdminAuthErrorMessage,
} from "./authErrors";
import { clearAdminAuthSession } from "./authStorage";

type SetAdminAuthState = (state: AdminAuthState) => void;

export function applyAdminAuthErrorState(
  error: unknown,
  setAdminAuthState: SetAdminAuthState,
): boolean {
  const errorCode = resolveAdminAuthErrorCode(error);

  if (errorCode === "permission_denied") {
    setAdminAuthState({
      status: "notAuthorized",
      reason: resolveAdminAuthErrorMessage(error),
    });
    return true;
  }

  if (errorCode === "sync_identity_failed") {
    clearAdminAuthSession();
    setAdminAuthState({ status: "signedOut" });
    return true;
  }

  return false;
}
