export async function logoutAdminUser(): Promise<void> {
  await fetch("/api/auth/logout", {
    cache: "no-store",
    method: "POST",
  });
}
