"use client";

import { useEffect, useRef } from "react";

import { useAdminAuth } from "@/features/auth";

export default function AuthCallbackPage() {
  const { authState, completeLogin } = useAdminAuth();
  const didStartRef = useRef(false);

  useEffect(() => {
    if (didStartRef.current) {
      return;
    }

    didStartRef.current = true;
    void completeLogin();
  }, [completeLogin]);

  return (
    <main className="flex min-h-svh items-center justify-center px-4">
      <div className="max-w-md space-y-3 rounded-2xl border bg-background p-6 text-center shadow-sm">
        <h1 className="text-xl font-semibold">ログイン処理中</h1>
        <p className="text-sm text-muted-foreground">
          認証結果を確認しています。
        </p>
        {authState.status === "error" ? (
          <p className="rounded-lg border border-destructive/25 bg-destructive/10 px-3 py-2 text-sm text-destructive">
            {authState.message}
          </p>
        ) : null}
      </div>
    </main>
  );
}
