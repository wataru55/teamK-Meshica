import type { ReactNode } from "react";

import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import type { AdminAuthState } from "@/features/auth/types";

export type RequireAdminAuthPresenterProps = {
  authState: AdminAuthState;
  children: ReactNode;
  onReturnToLogin: () => void;
};

function AuthGateLoading() {
  return (
    <div className="flex min-h-svh flex-col gap-4 p-6">
      <Skeleton className="h-10 w-64" />
      <Skeleton className="h-72 w-full" />
    </div>
  );
}

function AuthGateMessage({
  actionLabel,
  message,
  onAction,
  title,
}: {
  actionLabel: string;
  message: string;
  onAction: () => void;
  title: string;
}) {
  return (
    <main className="flex min-h-svh items-center justify-center px-4">
      <div className="max-w-md space-y-4 rounded-2xl border bg-background p-6 text-center shadow-sm">
        <h1 className="text-xl font-semibold">{title}</h1>
        <p className="text-sm text-muted-foreground">{message}</p>
        <Button onClick={onAction} type="button">
          {actionLabel}
        </Button>
      </div>
    </main>
  );
}

export function RequireAdminAuthPresenter({
  authState,
  children,
  onReturnToLogin,
}: RequireAdminAuthPresenterProps) {
  if (authState.status === "loading" || authState.status === "signedOut") {
    return <AuthGateLoading />;
  }

  if (authState.status === "notAuthorized") {
    return (
      <AuthGateMessage
        actionLabel="ログイン画面へ戻る"
        message={authState.reason}
        onAction={onReturnToLogin}
        title="権限がありません"
      />
    );
  }

  if (authState.status === "error") {
    return (
      <AuthGateMessage
        actionLabel="再ログインする"
        message={authState.message}
        onAction={onReturnToLogin}
        title="ログイン状態を確認できません"
      />
    );
  }

  return children;
}
