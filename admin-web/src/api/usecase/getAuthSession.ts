import {
  type ServerAdminAuthSession,
  toClientAdminAuthSession,
} from "@/api/domain/auth/models/session";

type GetAdminAuthSessionResult =
  | {
      authenticated: true;
      session: ReturnType<typeof toClientAdminAuthSession>;
    }
  | {
      authenticated: false;
    };

export class GetAuthSessionUseCase {
  execute(session: ServerAdminAuthSession | null): GetAdminAuthSessionResult {
    if (session === null) {
      return { authenticated: false };
    }

    return {
      authenticated: true,
      session: toClientAdminAuthSession(session),
    };
  }
}
