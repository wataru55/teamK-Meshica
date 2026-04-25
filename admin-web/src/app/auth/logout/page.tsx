"use client";

import { useEffect } from "react";

import { useAdminAuth } from "@/features/auth";

export default function AuthLogoutPage() {
  const { logout } = useAdminAuth();

  useEffect(() => {
    logout();
  }, [logout]);

  return null;
}
