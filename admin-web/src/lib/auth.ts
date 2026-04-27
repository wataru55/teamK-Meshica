type CurrentAdminUser = {
  id: string;
  name: string;
  email: string;
  role: "OrganizationAdmin";
};

export function getCurrentAdminUser(): CurrentAdminUser | null {
  return null;
}

export async function logoutAdminUser(): Promise<void> {
  await fetch("/api/auth/logout", {
    cache: "no-store",
    method: "POST",
  });
}
