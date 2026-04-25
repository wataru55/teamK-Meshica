type BuildAdminAuthorizationUrlInput = {
  authorizationUrl: string;
  redirectUri: string;
  expectedClientId: string;
  expectedCodeChallenge: string;
  state: string;
};

function assertSearchParamEquals(
  url: URL,
  key: string,
  expectedValue: string,
): void {
  const actualValue = url.searchParams.get(key);
  if (actualValue !== expectedValue) {
    throw new Error(`Invalid authorization_url ${key}`);
  }
}

export function buildAdminAuthorizationUrl({
  authorizationUrl,
  redirectUri,
  expectedClientId,
  expectedCodeChallenge,
  state,
}: BuildAdminAuthorizationUrlInput): string {
  const trimmedState = state.trim();
  if (trimmedState === "") {
    throw new Error("OIDC state is required");
  }

  const url = new URL(authorizationUrl);
  assertSearchParamEquals(url, "client_id", expectedClientId);
  assertSearchParamEquals(url, "response_type", "code");
  assertSearchParamEquals(url, "code_challenge", expectedCodeChallenge);
  assertSearchParamEquals(url, "code_challenge_method", "S256");
  url.searchParams.set("client_id", expectedClientId);
  url.searchParams.set("response_type", "code");
  url.searchParams.set("code_challenge", expectedCodeChallenge);
  url.searchParams.set("code_challenge_method", "S256");
  url.searchParams.set("state", trimmedState);
  url.searchParams.set("redirect_uri", redirectUri);

  return url.toString();
}
