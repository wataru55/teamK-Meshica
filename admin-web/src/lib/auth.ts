import {
  clearAdminAuthSession,
  readAdminAuthSession,
} from "@/features/auth/utils";

export type CurrentAdminUser = {
  id: string;
  name: string;
  email: string;
  role: "OrganizationAdmin";
};

export function getCurrentAdminUser(): CurrentAdminUser | null {
  const session = readAdminAuthSession();
  if (!session?.identity) {
    return null;
  }

  return {
    id: session.identity.userId,
    name: "Admin",
    email: "",
    role: "OrganizationAdmin",
  };
}

export function logoutAdminUser() {
  clearAdminAuthSession();
}
