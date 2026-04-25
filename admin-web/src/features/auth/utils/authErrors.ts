import { Code, ConnectError } from "@connectrpc/connect";
import { ErrorResponse } from "oidc-client-ts";

export type AdminAuthErrorCode =
  | "callback_state_mismatch"
  | "invalid_input"
  | "permission_denied"
  | "start_login_failed"
  | "sync_identity_failed"
  | "token_exchange_failed"
  | "unknown";

const authErrorMessages: Record<AdminAuthErrorCode, string> = {
  callback_state_mismatch:
    "ログイン状態を確認できませんでした。もう一度ログインしてください。",
  invalid_input: "入力内容を確認してください。",
  permission_denied: "この管理画面を利用する権限がありません。",
  start_login_failed: "ログインを開始できませんでした。",
  sync_identity_failed: "ログイン情報を同期できませんでした。",
  token_exchange_failed: "認証結果を確認できませんでした。",
  unknown: "ログイン処理に失敗しました。",
};

export function resolveAdminAuthErrorCode(error: unknown): AdminAuthErrorCode {
  if (error instanceof ErrorResponse) {
    return error.error === "invalid_grant"
      ? "token_exchange_failed"
      : "callback_state_mismatch";
  }

  const connectError = ConnectError.from(error);
  if (connectError.code === Code.PermissionDenied) {
    return "permission_denied";
  }
  if (connectError.code === Code.Unauthenticated) {
    return "sync_identity_failed";
  }

  return "unknown";
}

export function resolveAdminAuthErrorMessage(error: unknown): string {
  return authErrorMessages[resolveAdminAuthErrorCode(error)];
}
