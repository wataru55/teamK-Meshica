export type AdminAuthIdentity = {
  userId: string;
};

export type AdminAuthSession = {
  accessToken: string;
  expiresAt: number;
  identity?: AdminAuthIdentity;
  idToken?: string;
};

export type AdminAuthState =
  | { status: "loading" }
  | { status: "signedOut" }
  | { status: "signedIn"; session: AdminAuthSession }
  | { status: "notAuthorized"; reason: string }
  | { status: "error"; message: string };
