import { describe, expect, it } from "vitest";

import type { ServerAdminAuthSession } from "@/api/domain/auth/models/session";

import { GetAuthSessionUseCase } from "./getAuthSession";

const session = {
  accessToken: "access-token-1",
  expiresAt: 1_700_001_000,
  identity: {
    email: "admin@example.com",
    name: "管理者 太郎",
    userId: "user-1",
  },
} satisfies ServerAdminAuthSession;

describe("GetAuthSessionUseCase", () => {
  it("[正常系] sessionがない場合は未認証として返す", () => {
    const useCase = new GetAuthSessionUseCase();

    expect(useCase.execute(null)).toEqual({ authenticated: false });
  });

  it("[正常系] client向けsessionからaccessTokenを除外して返す", () => {
    const useCase = new GetAuthSessionUseCase();

    expect(useCase.execute(session)).toEqual({
      authenticated: true,
      session: {
        expiresAt: 1_700_001_000,
        identity: {
          email: "admin@example.com",
          name: "管理者 太郎",
          userId: "user-1",
        },
      },
    });
  });
});
