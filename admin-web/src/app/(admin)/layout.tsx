import { AdminShell } from "@/components/admin/admin-shell";
import { RequireAdminAuthContainer } from "@/features/auth";

export default function AdminLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <RequireAdminAuthContainer>
      <AdminShell>{children}</AdminShell>
    </RequireAdminAuthContainer>
  );
}
