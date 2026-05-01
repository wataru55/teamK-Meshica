import { Search, UserCheck, UserMinus, Users } from "lucide-react";

import {
  AlertDialog,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogMedia,
  AlertDialogTitle,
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
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCaption,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import type {
  PendingUserActivation,
  SearchBy,
  UserSearchState,
  UserStatus,
} from "@/features/users/types";

type UserManagementResultsRow = {
  departmentLabel: string;
  email: string;
  id: string;
  name: string;
  organizationName: string;
  status: UserStatus;
};

export type UserManagementSearchSectionProps = {
  isFetching: boolean;
  onQueryChange: (value: string) => void;
  onSearchByChange: (value: string) => void;
  onSearchSubmit: (
    event: React.FormEvent<HTMLFormElement>,
  ) => void | Promise<void>;
  query: string;
  searchBy: SearchBy;
};

export type UserManagementResultsSectionProps = {
  errorMessage: string | null;
  isFetching: boolean;
  togglingActivationUserId: string | null;
  onRequestActivate: (
    user: Pick<UserManagementResultsRow, "id" | "name">,
  ) => void;
  onRequestDeactivate: (
    user: Pick<UserManagementResultsRow, "id" | "name">,
  ) => void;
  rows: UserManagementResultsRow[];
  searchState: UserSearchState;
};

export type UserManagementActivationToggleDialogProps = {
  activationActionLabel: "Activate" | "Deactivate";
  isActivationPending: boolean;
  onActivationDialogOpenChange: (open: boolean) => void;
  onConfirmActivationToggle: () => void | Promise<void>;
  pendingActivation: PendingUserActivation | null;
};

export type UserManagementPresenterProps = {
  activationToggleDialog: UserManagementActivationToggleDialogProps;
  resultsSection: UserManagementResultsSectionProps;
  searchSection: UserManagementSearchSectionProps;
};

function buildUserManagementTableCaption(
  searchState: UserSearchState,
  rowCount: number,
): string {
  if (searchState.mode === "search") {
    return `${searchState.searchBy} 完全一致: ${searchState.query} (${rowCount} 件)`;
  }

  return `全ユーザー一覧 (${rowCount} 件)`;
}

function LoadingRows() {
  return ["row-1", "row-2", "row-3", "row-4"].map((rowKey) => (
    <TableRow key={rowKey}>
      <TableCell className="align-top">
        <div className="space-y-2">
          <Skeleton className="h-4 w-32" />
          <Skeleton className="h-3 w-48" />
          <Skeleton className="h-3 w-28" />
        </div>
      </TableCell>
      <TableCell className="align-top">
        <div className="space-y-2">
          <Skeleton className="h-4 w-28" />
          <Skeleton className="h-3 w-36" />
        </div>
      </TableCell>
      <TableCell className="align-top">
        <Skeleton className="h-7 w-20 rounded-full" />
      </TableCell>
      <TableCell className="text-right align-top">
        <div className="flex justify-end gap-2">
          <Skeleton className="h-7 w-24" />
        </div>
      </TableCell>
    </TableRow>
  ));
}

function UserStatusBadge({ status }: { status: UserStatus }) {
  if (status === "active") {
    return (
      <Badge className="rounded-full bg-emerald-500/12 px-3 py-1 text-emerald-700 hover:bg-emerald-500/12">
        Active
      </Badge>
    );
  }

  if (status === "inactive") {
    return (
      <Badge variant="secondary" className="rounded-full px-3 py-1">
        Inactive
      </Badge>
    );
  }

  return (
    <Badge variant="outline" className="rounded-full px-3 py-1">
      Unknown
    </Badge>
  );
}

function UserStatusActions({
  disabled,
  onActivate,
  onDeactivate,
  status,
}: {
  disabled: boolean;
  onActivate: () => void;
  onDeactivate: () => void;
  status: UserStatus;
}) {
  if (status === "active") {
    return (
      <Button
        variant="destructive"
        size="sm"
        onClick={onDeactivate}
        disabled={disabled}
      >
        <UserMinus className="size-4" />
        Deactivate
      </Button>
    );
  }

  if (status === "inactive") {
    return (
      <Button size="sm" onClick={onActivate} disabled={disabled}>
        <UserCheck className="size-4" />
        Activate
      </Button>
    );
  }

  return (
    <div className="flex justify-end gap-2">
      <Button
        variant="outline"
        size="sm"
        onClick={onActivate}
        disabled={disabled}
      >
        <UserCheck className="size-4" />
        Activate
      </Button>
      <Button
        variant="destructive"
        size="sm"
        onClick={onDeactivate}
        disabled={disabled}
      >
        <UserMinus className="size-4" />
        Deactivate
      </Button>
    </div>
  );
}

function UserManagementSearchSection({
  isFetching,
  onQueryChange,
  onSearchByChange,
  onSearchSubmit,
  query,
  searchBy,
}: UserManagementSearchSectionProps) {
  return (
    <Card className="border-white/70 bg-white/85 shadow-lg shadow-black/5 backdrop-blur-sm">
      <CardHeader className="gap-2">
        <CardTitle className="flex items-center gap-2 text-lg">
          <Search className="size-4" />
          検索条件
        </CardTitle>
        <CardDescription>
          userId、email、name のいずれか一方を選んで完全一致検索します。
        </CardDescription>
      </CardHeader>
      <CardContent>
        <form
          className="grid gap-4 lg:grid-cols-[auto_1fr_auto] lg:items-center"
          onSubmit={(event) => void onSearchSubmit(event)}
        >
          <Tabs value={searchBy} onValueChange={onSearchByChange}>
            <TabsList className="w-fit justify-start self-start">
              <TabsTrigger value="userId">userId</TabsTrigger>
              <TabsTrigger value="email">email</TabsTrigger>
              <TabsTrigger value="name">name</TabsTrigger>
            </TabsList>
          </Tabs>

          <Input
            aria-label={`${searchBy} で検索`}
            value={query}
            onChange={(event) => onQueryChange(event.target.value)}
            placeholder={
              searchBy === "userId"
                ? "user-1"
                : searchBy === "email"
                  ? "meshica.taro@example.com"
                  : "飯河 太郎"
            }
            disabled={isFetching}
          />

          <div className="flex gap-2 lg:justify-end">
            <Button type="submit" disabled={isFetching}>
              <Search className="size-4" />
              {isFetching ? "検索中..." : "検索"}
            </Button>
          </div>
        </form>
      </CardContent>
    </Card>
  );
}

function UserManagementResultsSection({
  errorMessage,
  isFetching,
  togglingActivationUserId,
  onRequestActivate,
  onRequestDeactivate,
  rows,
  searchState,
}: UserManagementResultsSectionProps) {
  const tableCaption = buildUserManagementTableCaption(
    searchState,
    rows.length,
  );

  return (
    <Card className="border-white/70 bg-white/85 shadow-lg shadow-black/5 backdrop-blur-sm">
      <CardHeader className="gap-2">
        <CardTitle className="flex items-center gap-2 text-lg">
          <Users className="size-4" />
          検索結果 / 一覧
        </CardTitle>
        {errorMessage !== null ? (
          <p className="text-sm text-destructive">{errorMessage}</p>
        ) : null}
      </CardHeader>
      <CardContent>
        <Table>
          <TableCaption>{tableCaption}</TableCaption>
          <TableHeader>
            <TableRow>
              <TableHead>ユーザー</TableHead>
              <TableHead>所属</TableHead>
              <TableHead>状態</TableHead>
              <TableHead className="text-right">操作</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {isFetching ? (
              <LoadingRows />
            ) : rows.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={4}
                  className="py-10 text-center text-sm text-muted-foreground"
                >
                  一致するユーザーが見つかりません。
                </TableCell>
              </TableRow>
            ) : (
              rows.map((row) => (
                <TableRow key={row.id}>
                  <TableCell className="align-top">
                    <div className="space-y-1">
                      <p className="font-medium text-foreground">{row.name}</p>
                      <p className="text-xs text-muted-foreground">
                        {row.email}
                      </p>
                      <p className="text-xs text-muted-foreground">{row.id}</p>
                    </div>
                  </TableCell>
                  <TableCell className="align-top">
                    <div className="space-y-1">
                      <p>{row.organizationName}</p>
                      <p className="text-xs text-muted-foreground">
                        {row.departmentLabel}
                      </p>
                    </div>
                  </TableCell>
                  <TableCell className="align-top">
                    <UserStatusBadge status={row.status} />
                  </TableCell>
                  <TableCell className="text-right align-top">
                    <UserStatusActions
                      status={row.status}
                      disabled={togglingActivationUserId === row.id}
                      onActivate={() => onRequestActivate(row)}
                      onDeactivate={() => onRequestDeactivate(row)}
                    />
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </CardContent>
    </Card>
  );
}

function UserManagementActivationToggleDialog({
  activationActionLabel,
  isActivationPending,
  onActivationDialogOpenChange,
  onConfirmActivationToggle,
  pendingActivation,
}: UserManagementActivationToggleDialogProps) {
  return (
    <AlertDialog
      open={pendingActivation !== null}
      onOpenChange={onActivationDialogOpenChange}
    >
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogMedia>
            {pendingActivation?.nextStatus === "active" ? (
              <UserCheck className="size-5" />
            ) : (
              <UserMinus className="size-5" />
            )}
          </AlertDialogMedia>
          <AlertDialogTitle>
            {pendingActivation?.userName} を {activationActionLabel} しますか
          </AlertDialogTitle>
          <AlertDialogDescription>
            実行すると、対象ユーザーの状態を {activationActionLabel}{" "}
            に更新します。
          </AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel disabled={isActivationPending}>
            キャンセル
          </AlertDialogCancel>
          <Button
            variant={
              pendingActivation?.nextStatus === "inactive"
                ? "destructive"
                : "default"
            }
            onClick={() => void onConfirmActivationToggle()}
            disabled={isActivationPending}
          >
            {isActivationPending ? "実行中..." : activationActionLabel}
          </Button>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}

export function UserManagementPresenter({
  activationToggleDialog,
  resultsSection,
  searchSection,
}: UserManagementPresenterProps) {
  return (
    <div className="space-y-6">
      <UserManagementSearchSection {...searchSection} />
      <UserManagementResultsSection {...resultsSection} />
      <UserManagementActivationToggleDialog {...activationToggleDialog} />
    </div>
  );
}
