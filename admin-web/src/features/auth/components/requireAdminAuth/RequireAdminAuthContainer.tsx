"use client";

import { useRouter } from "next/navigation";
import { type ReactNode, useEffect } from "react";

import { useAdminAuth } from "@/features/auth/hooks";
import {
  RequireAdminAuthPresenter,
  type RequireAdminAuthPresenterProps,
} from "./RequireAdminAuthPresenter";

type RequireAdminAuthContainerProps = {
  children: ReactNode;
};

export function RequireAdminAuthContainer({
  children,
}: RequireAdminAuthContainerProps) {
  const { authState, logout } = useAdminAuth();
  const router = useRouter();

  useEffect(() => {
    if (authState.status === "signedOut") {
      router.replace("/login");
    }
  }, [authState.status, router]);

  const presenterProps = {
    authState,
    children,
    onReturnToLogin: logout,
  } satisfies RequireAdminAuthPresenterProps;

  return <RequireAdminAuthPresenter {...presenterProps} />;
}
