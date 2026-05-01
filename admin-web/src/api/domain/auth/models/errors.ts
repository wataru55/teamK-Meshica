export type AdminAuthErrorCode =
  | "permission_denied"
  | "sync_identity_failed"
  | "unknown";

const authErrorMessages: Record<AdminAuthErrorCode, string> = {
  permission_denied: "この管理画面を利用する権限がありません。",
  sync_identity_failed: "ログイン情報を同期できませんでした。",
  unknown: "ログイン処理に失敗しました。",
};

export class AdminAuthInputError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "AdminAuthInputError";
  }
}

export function getAdminAuthErrorMessage(code: AdminAuthErrorCode): string {
  return authErrorMessages[code];
}
