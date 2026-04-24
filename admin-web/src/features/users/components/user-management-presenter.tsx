import { Search, UserCheck, UserMinus, Users } from "lucide-react";

import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogMedia,
  AlertDialogTitle,
  AlertDialogTrigger,
} from "@/components/ui/alert-dialog";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import {
  Table,
  TableBody,
  TableCaption,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";

const users = [
  {
    id: "usr_001",
    name: "Meshica Taro",
    email: "meshica.taro@example.com",
    organization: "Developer Experience",
    department: "Platform",
    status: "active" as const,
  },
  {
    id: "usr_002",
    name: "Meshica Hanako",
    email: "meshica.hanako@example.com",
    organization: "Media Division",
    department: "Product Growth",
    status: "inactive" as const,
  },
  {
    id: "usr_003",
    name: "Meshica Jiro",
    email: "meshica.jiro@example.com",
    organization: "AI Shift",
    department: "Business Planning",
    status: "active" as const,
  },
];

function UserStatusBadge({ status }: { status: "active" | "inactive" }) {
  if (status === "active") {
    return (
      <Badge className="rounded-full bg-emerald-500/12 px-3 py-1 text-emerald-700 hover:bg-emerald-500/12">
        Active
      </Badge>
    );
  }

  return (
    <Badge variant="secondary" className="rounded-full px-3 py-1">
      Inactive
    </Badge>
  );
}

function UserActivationAction({
  name,
  status,
}: {
  name: string;
  status: "active" | "inactive";
}) {
  if (status === "active") {
    return (
      <AlertDialog>
        <AlertDialogTrigger asChild>
          <Button variant="destructive" size="sm">
            <UserMinus className="size-4" />
            Deactivate
          </Button>
        </AlertDialogTrigger>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogMedia>
              <UserMinus className="size-5" />
            </AlertDialogMedia>
            <AlertDialogTitle>{name} を Deactivate しますか</AlertDialogTitle>
            <AlertDialogDescription>
              このダイアログは画面骨組み用です。実装時は確認後に DeactivateUser
              RPC を呼び出します。
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>キャンセル</AlertDialogCancel>
            <AlertDialogAction variant="destructive">
              実行する
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    );
  }

  return (
    <AlertDialog>
      <AlertDialogTrigger asChild>
        <Button size="sm">
          <UserCheck className="size-4" />
          Activate
        </Button>
      </AlertDialogTrigger>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogMedia>
            <UserCheck className="size-5" />
          </AlertDialogMedia>
          <AlertDialogTitle>{name} を Activate しますか</AlertDialogTitle>
          <AlertDialogDescription>
            このダイアログは画面骨組み用です。実装時は確認後に ActivateUser RPC
            を呼び出します。
          </AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel>キャンセル</AlertDialogCancel>
          <AlertDialogAction>実行する</AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}

export function UserManagementPresenter() {
  return (
    <div className="space-y-6">
      <Card className="border-white/70 bg-white/85 shadow-lg shadow-black/5 backdrop-blur-sm">
        <CardHeader className="gap-2">
          <CardTitle className="flex items-center gap-2 text-lg">
            <Search className="size-4" />
            検索条件
          </CardTitle>
          <CardDescription>
            email または name のどちらか一方を選んで完全一致検索します。
          </CardDescription>
        </CardHeader>
        <CardContent>
          <Tabs
            defaultValue="email"
            className="gap-4 lg:grid lg:grid-cols-[auto_1fr] lg:items-start"
          >
            <TabsList className="w-fit justify-start self-start">
              <TabsTrigger value="email">email</TabsTrigger>
              <TabsTrigger value="name">name</TabsTrigger>
            </TabsList>

            <TabsContent value="email" className="mt-0 flex-1 lg:col-start-2">
              <div className="grid gap-4 lg:grid-cols-[1fr_auto] lg:items-end">
                <div className="grid gap-2">
                  <Input
                    aria-label="email で検索"
                    id="user-search-email"
                    placeholder="meshica.taro@example.com"
                  />
                </div>
                <div className="flex gap-2 lg:justify-end">
                  <Button>
                    <Search className="size-4" />
                    検索
                  </Button>
                  <Button variant="outline">条件をクリア</Button>
                </div>
              </div>
            </TabsContent>

            <TabsContent value="name" className="mt-0 flex-1 lg:col-start-2">
              <div className="grid gap-4 lg:grid-cols-[1fr_auto] lg:items-end">
                <div className="grid gap-2">
                  <Input
                    aria-label="name で検索"
                    id="user-search-name"
                    placeholder="Meshica Taro"
                  />
                </div>
                <div className="flex gap-2 lg:justify-end">
                  <Button>
                    <Search className="size-4" />
                    検索
                  </Button>
                  <Button variant="outline">条件をクリア</Button>
                </div>
              </div>
            </TabsContent>
          </Tabs>
        </CardContent>
      </Card>

      <Card className="border-white/70 bg-white/85 shadow-lg shadow-black/5 backdrop-blur-sm">
        <CardHeader className="gap-2">
          <CardTitle className="flex items-center gap-2 text-lg">
            <Users className="size-4" />
            検索結果 / 一覧
          </CardTitle>
          <CardDescription>
            まずは画面骨組みとしてモック表示しています。API
            接続後は完全一致の結果だけをこのテーブルに反映します。
          </CardDescription>
        </CardHeader>
        <CardContent>
          <Table>
            <TableCaption>管理対象ユーザーの表示エリア</TableCaption>
            <TableHeader>
              <TableRow>
                <TableHead>ユーザー</TableHead>
                <TableHead>所属</TableHead>
                <TableHead>状態</TableHead>
                <TableHead className="text-right">操作</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {users.map((user) => (
                <TableRow key={user.id}>
                  <TableCell className="align-top">
                    <div className="space-y-1">
                      <p className="font-medium text-foreground">{user.name}</p>
                      <p className="text-xs text-muted-foreground">
                        {user.email}
                      </p>
                      <p className="text-xs text-muted-foreground">{user.id}</p>
                    </div>
                  </TableCell>
                  <TableCell className="align-top">
                    <div className="space-y-1">
                      <p>{user.organization}</p>
                      <p className="text-xs text-muted-foreground">
                        {user.department}
                      </p>
                    </div>
                  </TableCell>
                  <TableCell className="align-top">
                    <UserStatusBadge status={user.status} />
                  </TableCell>
                  <TableCell className="text-right align-top">
                    <UserActivationAction
                      name={user.name}
                      status={user.status}
                    />
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </CardContent>
      </Card>
    </div>
  );
}
