"use client";

import { useAtom } from "jotai";
import type { Store } from "jotai/vanilla/store";
import { useCallback } from "react";

import { adminAuthStateAtom } from "@/features/auth/states";
import { applyAdminAuthErrorState } from "@/features/auth/utils";
import {
  activateAdminUser,
  deactivateAdminUser,
} from "@/features/users/api/adminUsers";
import { userActivationToggleStateAtom } from "@/features/users/states";
import type {
  ActionableUserStatus,
  AdminUserListItem,
  PendingUserActivation,
  UserActivationOverrides,
  UserStatus,
} from "@/features/users/types";
import { pendingUserActivationSchema } from "@/features/users/types";
import { getConnectErrorMessage } from "@/features/users/utils/getConnectErrorMessage";

function buildPendingUserActivation(
  user: Pick<AdminUserListItem, "id" | "name">,
  nextStatus: ActionableUserStatus,
): PendingUserActivation {
  return pendingUserActivationSchema.parse({
    nextStatus,
    userId: user.id,
    userName: user.name,
  });
}

function buildNextUserActivationOverrides(
  current: UserActivationOverrides,
  pendingActivation: PendingUserActivation,
): UserActivationOverrides {
  return {
    ...current,
    [pendingActivation.userId]: pendingActivation.nextStatus,
  };
}

function getActivationActionLabel(
  pendingActivation: PendingUserActivation | null,
): "Activate" | "Deactivate" {
  return pendingActivation?.nextStatus === "active" ? "Activate" : "Deactivate";
}

function getActivationStatusFromOverrides(
  activationOverrides: UserActivationOverrides,
  userId: string,
  baseStatus: ActionableUserStatus,
): UserStatus {
  return activationOverrides[userId] ?? baseStatus;
}

function isActivationPendingForUser(
  pendingActivation: PendingUserActivation | null,
  togglingActivationUserId: string | null,
): boolean {
  return (
    pendingActivation !== null &&
    togglingActivationUserId === pendingActivation.userId
  );
}

async function runUserActivationToggle(
  pendingActivation: PendingUserActivation,
): Promise<void> {
  if (pendingActivation.nextStatus === "active") {
    await activateAdminUser(pendingActivation.userId);
    return;
  }

  await deactivateAdminUser(pendingActivation.userId);
}

export type UseUserActivationToggleResult = {
  activationActionLabel: "Activate" | "Deactivate";
  activationErrorMessage: string | null;
  getActivationStatus: (
    userId: string,
    baseStatus: ActionableUserStatus,
  ) => UserStatus;
  isActivationPending: boolean;
  togglingActivationUserId: string | null;
  onActivationDialogOpenChange: (open: boolean) => void;
  onConfirmActivationToggle: () => Promise<void>;
  onRequestActivate: (user: Pick<AdminUserListItem, "id" | "name">) => void;
  onRequestDeactivate: (user: Pick<AdminUserListItem, "id" | "name">) => void;
  pendingActivation: PendingUserActivation | null;
};

export function useUserActivationToggle(
  store?: Store,
): UseUserActivationToggleResult {
  const [activationToggleStore, setActivationToggleStore] = useAtom(
    userActivationToggleStateAtom,
    { store },
  );
  const [, setAdminAuthState] = useAtom(adminAuthStateAtom);

  const onConfirmActivationToggle = useCallback(async () => {
    const pendingActivation = activationToggleStore.pendingActivation;

    if (pendingActivation === null) {
      return;
    }

    setActivationToggleStore((current) => ({
      ...current,
      activationErrorMessage: null,
      togglingActivationUserId: pendingActivation.userId,
    }));

    try {
      await runUserActivationToggle(pendingActivation);

      setActivationToggleStore((current) => ({
        ...current,
        pendingActivation: null,
        activationOverrides: buildNextUserActivationOverrides(
          current.activationOverrides,
          pendingActivation,
        ),
      }));
    } catch (error) {
      setActivationToggleStore((current) => ({
        ...current,
        activationErrorMessage: getConnectErrorMessage(error),
      }));
      applyAdminAuthErrorState(error, setAdminAuthState);
    } finally {
      setActivationToggleStore((current) => ({
        ...current,
        togglingActivationUserId: null,
      }));
    }
  }, [
    activationToggleStore.pendingActivation,
    setActivationToggleStore,
    setAdminAuthState,
  ]);

  const getActivationStatus = useCallback(
    (userId: string, baseStatus: ActionableUserStatus): UserStatus =>
      getActivationStatusFromOverrides(
        activationToggleStore.activationOverrides,
        userId,
        baseStatus,
      ),
    [activationToggleStore.activationOverrides],
  );

  const onRequestActivate = useCallback(
    (user: Pick<AdminUserListItem, "id" | "name">) => {
      setActivationToggleStore((current) => ({
        ...current,
        pendingActivation: buildPendingUserActivation(user, "active"),
      }));
    },
    [setActivationToggleStore],
  );

  const onRequestDeactivate = useCallback(
    (user: Pick<AdminUserListItem, "id" | "name">) => {
      setActivationToggleStore((current) => ({
        ...current,
        pendingActivation: buildPendingUserActivation(user, "inactive"),
      }));
    },
    [setActivationToggleStore],
  );

  const onActivationDialogOpenChange = useCallback(
    (open: boolean) => {
      if (!open && activationToggleStore.togglingActivationUserId === null) {
        setActivationToggleStore((current) => ({
          ...current,
          pendingActivation: null,
        }));
      }
    },
    [activationToggleStore.togglingActivationUserId, setActivationToggleStore],
  );

  const activationActionLabel = getActivationActionLabel(
    activationToggleStore.pendingActivation,
  );
  const isActivationPending = isActivationPendingForUser(
    activationToggleStore.pendingActivation,
    activationToggleStore.togglingActivationUserId,
  );

  return {
    activationActionLabel,
    activationErrorMessage: activationToggleStore.activationErrorMessage,
    getActivationStatus,
    isActivationPending,
    togglingActivationUserId: activationToggleStore.togglingActivationUserId,
    onActivationDialogOpenChange,
    onConfirmActivationToggle,
    onRequestActivate,
    onRequestDeactivate,
    pendingActivation: activationToggleStore.pendingActivation,
  };
}
