"use client";

import { useState } from "react";

import { useAdminAuth } from "@/features/auth/hooks";
import { LoginPresenter, type LoginPresenterProps } from "./LoginPresenter";

export function LoginContainer() {
  const { authState, isPending, startLogin } = useAdminAuth();
  const [email, setEmail] = useState("");
  const isLoading = authState.status === "loading" || isPending;
  const presenterProps = {
    form: {
      email,
      errorMessage: authState.status === "error" ? authState.message : null,
      isLoading,
      onEmailChange: setEmail,
      onLoginSubmit: async (event) => {
        event.preventDefault();
        await startLogin(email);
      },
    },
  } satisfies LoginPresenterProps;

  return <LoginPresenter {...presenterProps} />;
}
