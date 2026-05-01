type AdminAuthIdentity = {
  email: string;
  name: string;
  userId: string;
};

export type AdminAuthSession = {
  expiresAt: number;
  identity?: AdminAuthIdentity;
};

export type AdminAuthState =
  | { status: "loading" }
  | { status: "signedOut" }
  | { status: "signedIn"; session: AdminAuthSession }
  | { status: "notAuthorized"; reason: string }
  | { status: "error"; message: string };
