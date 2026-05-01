"use client";

import { useAtomValue, useSetAtom } from "jotai";
import { ChevronDown, LogOut } from "lucide-react";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";

import { Button } from "@/components/ui/button";
import { Separator } from "@/components/ui/separator";
import { SidebarTrigger } from "@/components/ui/sidebar";
import { adminAuthStateAtom } from "@/features/auth/states";
import { logoutAdminUser } from "@/lib/auth";
import { cn } from "@/lib/utils";

const pageLabels: Record<string, string> = {
  "/": "ホーム",
  "/users": "ユーザー管理",
};

export function AdminHeader() {
  const pathname = usePathname();
  const router = useRouter();
  const currentPage = pageLabels[pathname] ?? "管理画面";
  const authState = useAtomValue(adminAuthStateAtom);
  const setAuthState = useSetAtom(adminAuthStateAtom);
  const currentUser =
    authState.status === "signedIn" ? authState.session.identity : null;
  const [menuOpen, setMenuOpen] = useState(false);
  const menuRef = useRef<HTMLDivElement>(null);
  const displayName = currentUser?.name ?? "Admin";
  const displayEmail = currentUser?.email ?? "";
  const initials = displayName
    .split(" ")
    .map((part) => part[0])
    .join("")
    .slice(0, 2)
    .toUpperCase();

  useEffect(() => {
    function handlePointerDown(event: MouseEvent) {
      if (menuRef.current && !menuRef.current.contains(event.target as Node)) {
        setMenuOpen(false);
      }
    }

    document.addEventListener("mousedown", handlePointerDown);
    return () => document.removeEventListener("mousedown", handlePointerDown);
  }, []);

  useEffect(() => {
    if (!pathname) {
      return;
    }
    setMenuOpen(false);
  }, [pathname]);

  async function handleLogout() {
    setMenuOpen(false);
    await logoutAdminUser();
    setAuthState({ status: "signedOut" });
    router.push("/login");
  }

  return (
    <header className="sticky top-0 z-20 border-b border-border/70 bg-background/80 backdrop-blur-sm">
      <div className="flex h-16 items-center justify-between gap-4 px-4 md:px-6 lg:px-8">
        <div className="flex min-w-0 items-center gap-3">
          <SidebarTrigger />
          <Separator orientation="vertical" className="h-5" />
          <div className="min-w-0">
            <p className="truncate text-[11px] font-semibold tracking-[0.24em] text-muted-foreground uppercase">
              Meshica Administrator
            </p>
            <p className="truncate text-sm font-medium text-foreground">
              {currentPage}
            </p>
          </div>
        </div>
        <div ref={menuRef} className="relative">
          <button
            type="button"
            onClick={() => setMenuOpen((open) => !open)}
            className="flex items-center gap-3 rounded-2xl border border-border/70 bg-background/70 px-3 py-2 text-left shadow-sm transition-colors hover:bg-muted/50 focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50 focus-visible:outline-none"
          >
            <div className="flex size-9 items-center justify-center rounded-full bg-primary text-xs font-semibold text-primary-foreground">
              {initials}
            </div>
            <div className="hidden min-w-0 md:block">
              <p className="truncate text-sm font-medium text-foreground">
                {displayName}
              </p>
              {displayEmail ? (
                <p className="truncate text-xs text-muted-foreground">
                  {displayEmail}
                </p>
              ) : null}
            </div>
            <ChevronDown
              className={cn(
                "size-4 text-muted-foreground transition-transform",
                menuOpen && "rotate-180",
              )}
            />
          </button>

          {menuOpen ? (
            <div className="absolute right-0 top-[calc(100%+0.5rem)] z-30 min-w-44 rounded-xl border border-border/70 bg-background/95 p-1 shadow-lg backdrop-blur-sm">
              <Button
                variant="ghost"
                className="w-full justify-start"
                onClick={handleLogout}
              >
                <LogOut className="size-4" />
                ログアウト
              </Button>
            </div>
          ) : null}
        </div>
      </div>
    </header>
  );
}
