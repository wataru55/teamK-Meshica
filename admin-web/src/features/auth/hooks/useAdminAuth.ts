"use client";

import { useAtom } from "jotai";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useTransition } from "react";
import { z } from "zod";

import { adminAuthStateAtom } from "@/features/auth/states";
import {
  type AdminAuthSession,
  adminLoginEmailSchema,
} from "@/features/auth/types";
import { resolveAdminAuthErrorMessage } from "@/features/auth/utils";

type UseAdminAuthOptions = {
  fetchImpl?: typeof fetch;
};

const adminAuthSessionSchema = z.object({
  expiresAt: z.number().int().positive(),
  identity: z.object({
    email: z.string().email(),
    name: z.string().min(1),
    userId: z.string().min(1),
  }),
}) satisfies z.ZodType<AdminAuthSession>;

const adminAuthSessionResponseSchema = z.discriminatedUnion("authenticated", [
  z.object({
    authenticated: z.literal(true),
    session: adminAuthSessionSchema,
  }),
  z.object({
    authenticated: z.literal(false),
  }),
]);

const startLoginResponseSchema = z.object({
  authorizationUrl: z.string().url(),
});

const errorResponseSchema = z.object({
  message: z.string().min(1),
});

async function readErrorMessage(response: Response): Promise<string> {
  try {
    return errorResponseSchema.parse(await response.json()).message;
  } catch {
    return "ログイン処理に失敗しました。";
  }
}

// NOTE: optionsはテストでのみ使用する
export function useAdminAuth(options: UseAdminAuthOptions = {}) {
  const [authState, setAuthState] = useAtom(adminAuthStateAtom);
  const [isPending, startTransition] = useTransition();
  const fetchImpl = options.fetchImpl ?? fetch;
  const router = useRouter();

  useEffect(() => {
    let isCancelled = false;

    async function loadSession() {
      try {
        const response = await fetchImpl("/api/auth/session", {
          cache: "no-store",
        });

        if (!response.ok) {
          if (!isCancelled) {
            setAuthState({ status: "signedOut" });
          }
          return;
        }

        const sessionResponse = adminAuthSessionResponseSchema.parse(
          await response.json(),
        );
        if (isCancelled) {
          return;
        }

        setAuthState(
          sessionResponse.authenticated
            ? {
                session: sessionResponse.session,
                status: "signedIn",
              }
            : { status: "signedOut" },
        );
      } catch {
        if (!isCancelled) {
          setAuthState({ status: "signedOut" });
        }
      }
    }

    void loadSession();

    return () => {
      isCancelled = true;
    };
  }, [fetchImpl, setAuthState]);

  const startLogin = useCallback(
    async (email: string) => {
      const parsedEmail = adminLoginEmailSchema.safeParse(email);
      if (!parsedEmail.success) {
        setAuthState({
          status: "error",
          message:
            parsedEmail.error.issues[0]?.message ??
            "メールアドレスの形式が正しくありません。",
        });
        return;
      }

      try {
        setAuthState({ status: "loading" });
        const response = await fetchImpl("/api/auth/start", {
          body: JSON.stringify({ email: parsedEmail.data }),
          cache: "no-store",
          headers: {
            "content-type": "application/json",
          },
          method: "POST",
        });

        if (!response.ok) {
          setAuthState({
            message: await readErrorMessage(response),
            status: "error",
          });
          return;
        }

        const startLoginResponse = startLoginResponseSchema.parse(
          await response.json(),
        );
        window.location.assign(startLoginResponse.authorizationUrl);
      } catch (error) {
        setAuthState({
          status: "error",
          message: resolveAdminAuthErrorMessage(error),
        });
      }
    },
    [fetchImpl, setAuthState],
  );

  const logout = useCallback(async () => {
    try {
      const response = await fetchImpl("/api/auth/logout", {
        cache: "no-store",
        method: "POST",
      });
      if (!response.ok) {
        setAuthState({
          message: await readErrorMessage(response),
          status: "error",
        });
        return;
      }

      startTransition(() => {
        setAuthState({ status: "signedOut" });
        router.replace("/login");
      });
    } catch (error) {
      setAuthState({
        message: resolveAdminAuthErrorMessage(error),
        status: "error",
      });
    }
  }, [fetchImpl, router, setAuthState]);

  return {
    authState,
    isPending,
    logout,
    startLogin,
  };
}
