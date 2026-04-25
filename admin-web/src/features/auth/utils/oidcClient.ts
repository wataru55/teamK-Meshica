import { OidcClient, WebStorageStateStore } from "oidc-client-ts";

import { readAdminAuthEnv, resolveAdminAuthRedirectUri } from "../types";

export function createAdminOidcClient(windowRef: Window = window): OidcClient {
  const env = readAdminAuthEnv();

  return new OidcClient({
    authority: env.NEXT_PUBLIC_AUTH_AUTHORITY,
    client_id: env.NEXT_PUBLIC_AUTH_CLIENT_ID,
    loadUserInfo: false,
    redirect_uri: resolveAdminAuthRedirectUri(windowRef, env),
    response_type: "code",
    scope: env.NEXT_PUBLIC_AUTH_SCOPE,
    stateStore: new WebStorageStateStore({
      prefix: "meshica.admin.oidc.",
      store: windowRef.sessionStorage,
    }),
  });
}
