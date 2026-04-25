"use client";

import { useAtom } from "jotai";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useTransition } from "react";

import {
  createIdentityApi,
  type IdentityApi,
} from "@/features/auth/api/identity";
import { adminAuthStateAtom } from "@/features/auth/states";
import {
  type AdminAuthSession,
  adminLoginEmailSchema,
  readAdminAuthEnv,
  resolveAdminAuthRedirectUri,
} from "@/features/auth/types";
import {
  buildAdminAuthorizationUrl,
  clearAdminAuthSession,
  createAdminOidcClient,
  readAdminAuthSession,
  resolveAdminAuthErrorMessage,
  writeAdminAuthSession,
} from "@/features/auth/utils";

type UseAdminAuthOptions = {
  identityApi?: IdentityApi;
};

// NOTE: optionsはテストでのみ使用する
export function useAdminAuth(options: UseAdminAuthOptions = {}) {
  const [authState, setAuthState] = useAtom(adminAuthStateAtom);
  const [isPending, startTransition] = useTransition();
  const router = useRouter();

  useEffect(() => {
    const session = readAdminAuthSession();
    setAuthState(
      session ? { status: "signedIn", session } : { status: "signedOut" },
    );
  }, [setAuthState]);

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
        const normalizedEmail = parsedEmail.data;
        const env = readAdminAuthEnv();
        const oidcClient = createAdminOidcClient();
        const signinRequest = await oidcClient.createSigninRequest({
          state: { email: normalizedEmail },
          skipUserInfo: true,
        });
        const pkceCodeChallenge = signinRequest.state.code_challenge;
        if (!pkceCodeChallenge) {
          throw new Error("PKCE code challenge was not generated");
        }

        const identityApi = options.identityApi ?? createIdentityApi();
        const response = await identityApi.startLogin({
          email: normalizedEmail,
          pkceCodeChallenge,
        });

        window.location.assign(
          buildAdminAuthorizationUrl({
            authorizationUrl: response.authorizationUrl,
            redirectUri: resolveAdminAuthRedirectUri(window, env),
            expectedClientId: env.NEXT_PUBLIC_AUTH_CLIENT_ID,
            expectedCodeChallenge: pkceCodeChallenge,
            state: signinRequest.state.id,
          }),
        );
      } catch (error) {
        setAuthState({
          status: "error",
          message: resolveAdminAuthErrorMessage(error),
        });
      }
    },
    [options.identityApi, setAuthState],
  );

  const completeLogin = useCallback(
    async (callbackUrl: string = window.location.href) => {
      // NOTE: callbackUrl引数はテストでのみ使用する。通常はブラウザのクエリ(https://xxx?code=xxx&state=xxx)がデフォルトで渡される
      try {
        setAuthState({ status: "loading" });
        const oidcClient = createAdminOidcClient();
        const signinResponse =
          await oidcClient.processSigninResponse(callbackUrl); // NOTE: callbackUrl + code_verifierを送信
        if (typeof signinResponse.expires_at !== "number") {
          throw new Error("Access token expiration is missing");
        }

        const session = {
          accessToken: signinResponse.access_token,
          expiresAt: signinResponse.expires_at,
          idToken: signinResponse.id_token,
        } satisfies AdminAuthSession;

        writeAdminAuthSession(session);

        const identityApi = options.identityApi ?? createIdentityApi();
        const identity = await identityApi.syncIdentity(session.accessToken);
        const syncedSession = {
          ...session,
          identity: {
            userId: identity.userId,
          },
        } satisfies AdminAuthSession;

        writeAdminAuthSession(syncedSession);
        startTransition(() => {
          setAuthState({ status: "signedIn", session: syncedSession });
          router.replace("/");
        });
      } catch (error) {
        clearAdminAuthSession();
        setAuthState({
          status: "error",
          message: resolveAdminAuthErrorMessage(error),
        });
      }
    },
    [options.identityApi, router, setAuthState],
  );

  const logout = useCallback(() => {
    clearAdminAuthSession();
    setAuthState({ status: "signedOut" });
    router.replace("/login");
  }, [router, setAuthState]);

  return {
    authState,
    completeLogin,
    isPending,
    logout,
    startLogin,
  };
}
