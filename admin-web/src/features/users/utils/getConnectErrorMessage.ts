import { ConnectError } from "@connectrpc/connect";

export function getConnectErrorMessage(error: unknown): string {
  const connectError = ConnectError.from(error);
  return connectError.rawMessage || connectError.message;
}
