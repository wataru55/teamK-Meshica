import { ArrowRight, Users } from "lucide-react";
import Link from "next/link";

import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";

export function DashboardHomePresenter() {
  return (
    <div className="mx-auto flex w-full max-w-3xl">
      <Card className="w-full border-white/70 bg-white/85 shadow-lg shadow-black/5 backdrop-blur-sm">
        <CardHeader className="gap-3">
          <div className="flex size-12 items-center justify-center rounded-2xl bg-muted">
            <Users className="size-5" />
          </div>
          <div className="space-y-2">
            <CardTitle className="text-2xl">ユーザー管理</CardTitle>
            <CardDescription className="leading-6">
              ユーザーの検索と Activate / Deactivate を行います。
            </CardDescription>
          </div>
        </CardHeader>
        <CardContent>
          <Button asChild>
            <Link href="/users">
              ユーザー管理画面へ
              <ArrowRight className="size-4" />
            </Link>
          </Button>
        </CardContent>
      </Card>
    </div>
  );
}
