"use client";

import type { ReactNode } from "react";

import { AdminHeader } from "@/components/admin/admin-header";
import { AdminSidebar } from "@/components/admin/admin-sidebar";
import { SidebarInset, SidebarProvider } from "@/components/ui/sidebar";
import { TooltipProvider } from "@/components/ui/tooltip";

type AdminShellProps = {
  children: ReactNode;
};

export function AdminShell({ children }: AdminShellProps) {
  return (
    <TooltipProvider>
      <SidebarProvider defaultOpen>
        <AdminSidebar />
        <SidebarInset className="min-h-svh bg-transparent">
          <AdminHeader />
          <div className="flex flex-1 flex-col px-4 py-6 md:px-6 lg:px-8">
            {children}
          </div>
        </SidebarInset>
      </SidebarProvider>
    </TooltipProvider>
  );
}
