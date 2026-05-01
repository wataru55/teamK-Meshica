import { Code, ConnectError } from "@connectrpc/connect";

type AdminAuthErrorCode =
  | "permission_denied"
  | "sync_identity_failed"
  | "unknown";

const authErrorMessages: Record<AdminAuthErrorCode, string> = {
  permission_denied: "この管理画面を利用する権限がありません。",
  sync_identity_failed: "ログイン情報を同期できませんでした。",
  unknown: "ログイン処理に失敗しました。",
};

export function resolveAdminAuthErrorCode(error: unknown): AdminAuthErrorCode {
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
