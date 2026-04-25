import { ShieldCheck } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Input } from "@/components/ui/input";

export type LoginFormProps = {
  email: string;
  errorMessage: string | null;
  isLoading: boolean;
  onEmailChange: (value: string) => void;
  onLoginSubmit: (
    event: React.FormEvent<HTMLFormElement>,
  ) => void | Promise<void>;
};

export type LoginPresenterProps = {
  form: LoginFormProps;
};

export function LoginPresenter({ form }: LoginPresenterProps) {
  const { email, errorMessage, isLoading, onEmailChange, onLoginSubmit } = form;

  return (
    <Card className="w-full max-w-md border-white/70 bg-white/90 shadow-xl shadow-black/5 backdrop-blur-sm">
      <CardHeader className="gap-3">
        <div className="flex size-12 items-center justify-center rounded-2xl bg-primary text-primary-foreground shadow-sm">
          <ShieldCheck className="size-6" />
        </div>
        <div className="space-y-1">
          <CardTitle className="text-2xl">Meshica Administrator</CardTitle>
          <CardDescription>
            PERMAN 認証でログインして、管理画面を利用します。
          </CardDescription>
        </div>
      </CardHeader>
      <form onSubmit={(event) => void onLoginSubmit(event)}>
        <CardContent className="space-y-4 text-sm text-muted-foreground">
          <div className="space-y-2">
            <label
              className="font-medium text-foreground"
              htmlFor="admin-email"
            >
              メールアドレス
            </label>
            <Input
              autoComplete="email"
              disabled={isLoading}
              id="admin-email"
              inputMode="email"
              onChange={(event) => onEmailChange(event.target.value)}
              placeholder="name@example.com"
              type="email"
              value={email}
            />
          </div>
          {errorMessage !== null ? (
            <p className="rounded-lg border border-destructive/25 bg-destructive/10 px-3 py-2 text-destructive">
              {errorMessage}
            </p>
          ) : null}
        </CardContent>
        <CardFooter>
          <Button className="w-full" disabled={isLoading} type="submit">
            {isLoading ? "ログイン処理中" : "PERMAN でログイン"}
          </Button>
        </CardFooter>
      </form>
    </Card>
  );
}
