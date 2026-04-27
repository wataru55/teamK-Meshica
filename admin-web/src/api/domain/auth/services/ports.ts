import type {
  AdminAuthTransaction,
  ServerAdminAuthSession,
} from "../models/session";

export type AdminAuthConfig = {
  redirectUri: string;
  scope: string;
};

export type AdminOidcConfig = AdminAuthConfig & {
  authorizationEndpoint: string;
  clientId: string;
  providerOrigin: string;
  tokenEndpoint: string;
};

type AdminIdentity = {
  userId: string;
};

export type AdminIdentityGateway = {
  startLogin: (input: {
    email: string;
  }) => Promise<{ authorizationUrl: string }>;
  syncIdentity: (accessToken: string) => Promise<AdminIdentity>;
};

type OidcAuthorizationRequest = {
  codeChallenge: string;
  state: string;
  stateStorage: string;
};

export type OidcAuthorizationGateway = {
  createAuthorizationRequest: (input: {
    authConfig: AdminOidcConfig;
    state?: unknown;
  }) => Promise<OidcAuthorizationRequest>;
  processAuthorizationCallback: (input: {
    authConfig: AdminOidcConfig;
    callbackUrl: string;
    expectedState: string;
    stateStorage: string;
  }) => Promise<{
    accessToken: string;
    expiresAt: number;
  }>;
};

export type StartAdminAuthResult = {
  authorizationUrl: string;
  transaction: AdminAuthTransaction;
};

export type CompleteAdminAuthCallbackResult =
  | { status: "redirectToLogin" }
  | {
      status: "signedIn";
      session: ServerAdminAuthSession;
    };
