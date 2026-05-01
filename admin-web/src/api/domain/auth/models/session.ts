import { z } from "zod";

const SESSION_CLOCK_SKEW_SECONDS = 30;
const TRANSACTION_MAX_AGE_SECONDS = 5 * 60;

const adminAuthIdentitySchema = z
  .object({
    email: z.string().trim().email(),
    name: z.string().trim().min(1),
    userId: z.string().min(1),
  })
  .strict();

export const serverAdminAuthSessionSchema = z
  .object({
    accessToken: z.string().min(1),
    expiresAt: z.number().int().positive(),
    identity: adminAuthIdentitySchema,
  })
  .strict();

export const adminAuthTransactionSchema = z
  .object({
    authorizationEndpoint: z.string().url(),
    clientId: z.string().min(1),
    codeChallenge: z.string().min(1),
    createdAt: z.number().int().positive(),
    email: z.string().email(),
    oidcStateStorage: z.string().min(1),
    providerOrigin: z.string().url(),
    redirectUri: z.string().url(),
    state: z.string().min(1),
    tokenEndpoint: z.string().url(),
  })
  .strict();

export type ServerAdminAuthSession = z.infer<
  typeof serverAdminAuthSessionSchema
>;
export type AdminAuthTransaction = z.infer<typeof adminAuthTransactionSchema>;

export function isSessionExpired(
  session: Pick<ServerAdminAuthSession, "expiresAt">,
  nowSeconds = Math.floor(Date.now() / 1000),
): boolean {
  return session.expiresAt <= nowSeconds + SESSION_CLOCK_SKEW_SECONDS;
}

export function isTransactionExpired(
  transaction: Pick<AdminAuthTransaction, "createdAt">,
  nowMilliseconds = Date.now(),
): boolean {
  return (
    transaction.createdAt + TRANSACTION_MAX_AGE_SECONDS * 1000 <=
    nowMilliseconds
  );
}

export function getSessionCookieMaxAge(
  session: Pick<ServerAdminAuthSession, "expiresAt">,
  nowSeconds = Math.floor(Date.now() / 1000),
): number {
  return Math.max(
    0,
    session.expiresAt - nowSeconds - SESSION_CLOCK_SKEW_SECONDS,
  );
}

export function getTransactionCookieMaxAge(): number {
  return TRANSACTION_MAX_AGE_SECONDS;
}

export function toClientAdminAuthSession(session: ServerAdminAuthSession): {
  expiresAt: number;
  identity: { email: string; name: string; userId: string };
} {
  return {
    expiresAt: session.expiresAt,
    identity: session.identity,
  };
}
