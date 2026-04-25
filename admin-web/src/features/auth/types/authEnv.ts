import { z } from "zod";

const adminAuthEnvSchema = z.object({
  NEXT_PUBLIC_AUTH_AUTHORITY: z.string().trim().url(),
  NEXT_PUBLIC_AUTH_CLIENT_ID: z.string().trim().min(1),
  NEXT_PUBLIC_AUTH_REDIRECT_URI: z.string().trim().url().optional(),
  NEXT_PUBLIC_AUTH_SCOPE: z
    .string()
    .trim()
    .min(1)
    .default("openid email profile"),
});

export type AdminAuthEnv = z.infer<typeof adminAuthEnvSchema>;

type AdminAuthEnvInput = {
  NEXT_PUBLIC_AUTH_AUTHORITY?: string;
  NEXT_PUBLIC_AUTH_CLIENT_ID?: string;
  NEXT_PUBLIC_AUTH_REDIRECT_URI?: string;
  NEXT_PUBLIC_AUTH_SCOPE?: string;
};

function readPublicAdminAuthEnv(): AdminAuthEnvInput {
  return {
    NEXT_PUBLIC_AUTH_AUTHORITY: process.env.NEXT_PUBLIC_AUTH_AUTHORITY,
    NEXT_PUBLIC_AUTH_CLIENT_ID: process.env.NEXT_PUBLIC_AUTH_CLIENT_ID,
    NEXT_PUBLIC_AUTH_REDIRECT_URI: process.env.NEXT_PUBLIC_AUTH_REDIRECT_URI,
    NEXT_PUBLIC_AUTH_SCOPE: process.env.NEXT_PUBLIC_AUTH_SCOPE,
  };
}

export function readAdminAuthEnv(
  env: AdminAuthEnvInput = readPublicAdminAuthEnv(),
): AdminAuthEnv {
  return adminAuthEnvSchema.parse(env);
}

export function resolveAdminAuthRedirectUri(
  windowRef: Pick<Window, "location">,
  env: AdminAuthEnv = readAdminAuthEnv(),
): string {
  return (
    env.NEXT_PUBLIC_AUTH_REDIRECT_URI ??
    `${windowRef.location.origin}/auth/callback`
  );
}
