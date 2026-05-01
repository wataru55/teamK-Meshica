import { ConnectError } from "@connectrpc/connect";

export function getConnectErrorMessage(error: unknown): string {
  const connectError = ConnectError.from(error);

  return (
    connectError.rawMessage ||
    connectError.message ||
    "ユーザー情報の取得に失敗しました。"
  );
}
