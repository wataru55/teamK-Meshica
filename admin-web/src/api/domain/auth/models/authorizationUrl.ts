type BuildAdminAuthorizationUrlInput = {
  codeChallenge: string;
  authorizationUrl: string;
  redirectUri: string;
  state: string;
};

type AdminAuthorizationUrlOidcProvider = {
  authorizationEndpoint: string;
  providerOrigin: string;
  tokenEndpoint: string;
};

function assertSearchParamExists(url: URL, key: string): void {
  const actualValue = url.searchParams.get(key);
  if (actualValue === null || actualValue.trim() === "") {
    throw new Error(`Invalid authorization_url ${key}`);
  }
}

function assertHttpUrl(url: URL): void {
  if (url.protocol !== "https:" && url.protocol !== "http:") {
    throw new Error("Invalid authorization_url protocol");
  }
}

export function buildAdminAuthorizationUrl({
  authorizationUrl,
  codeChallenge,
  redirectUri,
  state,
}: BuildAdminAuthorizationUrlInput): string {
  const trimmedState = state.trim();
  if (trimmedState === "") {
    throw new Error("OIDC state is required");
  }

  const url = new URL(authorizationUrl);
  assertSearchParamExists(url, "client_id");
  url.searchParams.set("code_challenge", codeChallenge);
  url.searchParams.set("code_challenge_method", "S256");
  url.searchParams.set("redirect_uri", redirectUri);
  url.searchParams.set("state", trimmedState);

  return url.toString();
}

export function readAdminAuthorizationUrlClientId(
  authorizationUrl: string,
): string {
  const url = new URL(authorizationUrl);
  assertHttpUrl(url);
  assertSearchParamExists(url, "client_id");

  return url.searchParams.get("client_id") ?? "";
}

export function readAdminAuthorizationUrlOidcProvider(
  authorizationUrl: string,
): AdminAuthorizationUrlOidcProvider {
  const url = new URL(authorizationUrl);
  assertHttpUrl(url);

  return {
    authorizationEndpoint: new URL("/oauth2/authorize", url.origin).toString(),
    providerOrigin: url.origin,
    tokenEndpoint: new URL("/oauth2/token", url.origin).toString(),
  };
}
