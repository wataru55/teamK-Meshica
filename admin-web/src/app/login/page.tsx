import { ShieldCheck, SquareArrowOutUpRight } from "lucide-react";
import Link from "next/link";

import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";

export const metadata = {
  title: "Login",
};

export default function LoginPage() {
  return (
    <main className="flex min-h-svh items-center justify-center px-4 py-10">
      <Card className="w-full max-w-md border-white/70 bg-white/90 shadow-xl shadow-black/5 backdrop-blur-sm">
        <CardHeader className="gap-3">
          <div className="flex size-12 items-center justify-center rounded-2xl bg-primary text-primary-foreground shadow-sm">
            <ShieldCheck className="size-6" />
          </div>
          <div className="space-y-1">
            <CardTitle className="text-2xl">Meshica Administrator</CardTitle>
            <CardDescription>
              社内向けの管理画面です。PERMAN
              認証の接続先が用意できたら、ここからログインを開始します。
            </CardDescription>
          </div>
        </CardHeader>
        <CardContent className="space-y-3 text-sm text-muted-foreground">
          <p>
            現在は画面骨組みの段階です。ユーザー管理画面とホーム画面への導線を先に整えています。
          </p>
          <p>
            ログイン完了後は、ユーザーの検索と Activate / Deactivate
            をこの管理画面から実行する想定です。
          </p>
        </CardContent>
        <CardFooter className="flex-col items-stretch gap-2 sm:flex-row">
          <Button className="flex-1" disabled>
            PERMAN でログイン
          </Button>
          <Button asChild variant="outline" className="flex-1">
            <Link href="/">
              ホームを見る
              <SquareArrowOutUpRight className="size-4" />
            </Link>
          </Button>
        </CardFooter>
      </Card>
    </main>
  );
}
