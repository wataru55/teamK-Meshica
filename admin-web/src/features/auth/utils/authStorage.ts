import { z } from "zod";

import type { AdminAuthSession } from "@/features/auth/types";

const ADMIN_AUTH_SESSION_STORAGE_KEY = "meshica.admin.auth.session.v1";

type AuthSessionStorage = Pick<Storage, "getItem" | "removeItem" | "setItem">;

const adminAuthSessionSchema = z
  .object({
    accessToken: z.string().min(1),
    expiresAt: z.number().int().positive(),
    identity: z
      .object({
        userId: z.string().min(1),
      })
      .optional(),
    idToken: z.string().min(1).optional(),
  })
  .strict() satisfies z.ZodType<AdminAuthSession>;

function getBrowserSessionStorage(): AuthSessionStorage | null {
  if (typeof window === "undefined") {
    return null;
  }

  return window.sessionStorage;
}

function isExpired(expiresAt: number): boolean {
  return expiresAt <= Math.floor(Date.now() / 1000);
}

export function readAdminAuthSession(
  storage: AuthSessionStorage | null = getBrowserSessionStorage(),
): AdminAuthSession | null {
  if (storage === null) {
    return null;
  }

  const sessionJson = storage.getItem(ADMIN_AUTH_SESSION_STORAGE_KEY);
  if (sessionJson === null) {
    return null;
  }

  let parsedSessionJson: unknown;
  try {
    parsedSessionJson = JSON.parse(sessionJson);
  } catch {
    clearAdminAuthSession(storage);
    return null;
  }

  const parsedSession = adminAuthSessionSchema.safeParse(parsedSessionJson);
  if (!parsedSession.success || isExpired(parsedSession.data.expiresAt)) {
    clearAdminAuthSession(storage);
    return null;
  }

  return parsedSession.data;
}

export function writeAdminAuthSession(
  session: AdminAuthSession,
  storage: AuthSessionStorage | null = getBrowserSessionStorage(),
): void {
  if (storage === null) {
    return;
  }

  storage.setItem(
    ADMIN_AUTH_SESSION_STORAGE_KEY,
    JSON.stringify(adminAuthSessionSchema.parse(session)),
  );
}

export function clearAdminAuthSession(
  storage: Pick<Storage, "removeItem"> | null = getBrowserSessionStorage(),
): void {
  if (storage === null) {
    return;
  }

  storage.removeItem(ADMIN_AUTH_SESSION_STORAGE_KEY);
}
