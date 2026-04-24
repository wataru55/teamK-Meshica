export type CurrentAdminUser = {
  id: string;
  name: string;
  email: string;
  role: "OrganizationAdmin";
};

const mockCurrentAdminUser: CurrentAdminUser = {
  id: "admin_001",
  name: "Meshica Admin",
  email: "meshica.admin@cyberagent.local",
  role: "OrganizationAdmin",
};

export function getCurrentAdminUser(): CurrentAdminUser {
  return mockCurrentAdminUser;
}

export function logoutAdminUser() {
  // Placeholder until PERMAN session handling is wired in.
}
