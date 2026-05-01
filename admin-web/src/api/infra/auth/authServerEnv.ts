import { z } from "zod";

const adminAuthServerEnvSchema = z.object({
  redirectUri: z.string().trim().url().optional(),
  scope: z.string().trim().min(1).default("openid email profile"),
});

type AdminAuthServerEnv = z.infer<typeof adminAuthServerEnvSchema>;

type AdminAuthServerEnvInput = Record<string, string | undefined>;

export function readAdminAuthServerEnv(
  env: AdminAuthServerEnvInput = process.env,
): AdminAuthServerEnv {
  return adminAuthServerEnvSchema.parse({
    redirectUri: env.AUTH_REDIRECT_URI ?? env.NEXT_PUBLIC_AUTH_REDIRECT_URI,
    scope: env.AUTH_SCOPE ?? env.NEXT_PUBLIC_AUTH_SCOPE,
  });
}

export function resolveAdminAuthServerRedirectUri(
  origin: string,
  env: AdminAuthServerEnv = readAdminAuthServerEnv(),
): string {
  return env.redirectUri ?? `${origin}/api/auth/callback`;
}
