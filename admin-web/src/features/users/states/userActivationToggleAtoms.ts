import { atom } from "jotai";

import type {
  PendingUserActivation,
  UserActivationOverrides,
} from "@/features/users/types";

type UserActivationToggleStore = {
  activationErrorMessage: string | null;
  activationOverrides: UserActivationOverrides;
  pendingActivation: PendingUserActivation | null;
  togglingActivationUserId: string | null;
};

export const initialUserActivationToggleStore: UserActivationToggleStore = {
  activationErrorMessage: null,
  activationOverrides: {},
  pendingActivation: null,
  togglingActivationUserId: null,
};

export const userActivationToggleStateAtom = atom<UserActivationToggleStore>(
  initialUserActivationToggleStore,
);
