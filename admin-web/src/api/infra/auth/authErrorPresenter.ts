import { Code, ConnectError } from "@connectrpc/connect";
import {
  type AdminAuthErrorCode,
  AdminAuthInputError,
  getAdminAuthErrorMessage,
} from "@/api/domain/auth/models/errors";

function resolveAdminAuthErrorCode(error: unknown): AdminAuthErrorCode {
  if (error instanceof AdminAuthInputError) {
    return "unknown";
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
  if (error instanceof AdminAuthInputError) {
    return error.message;
  }

  return getAdminAuthErrorMessage(resolveAdminAuthErrorCode(error));
}

export function resolveAdminAuthErrorStatus(error: unknown): number {
  return error instanceof AdminAuthInputError ? 400 : 500;
}
