import { atom } from "jotai";

import type {
  PendingUserActivation,
  UserActivationOverrides,
} from "@/features/users/types";

type UserActivationToggleStore = {
  activationErrorMessage: string | null;
  pendingActivation: PendingUserActivation | null;
  togglingActivationUserId: string | null;
  activationOverrides: UserActivationOverrides;
};

export const initialUserActivationToggleStore: UserActivationToggleStore = {
  activationErrorMessage: null,
  pendingActivation: null,
  togglingActivationUserId: null,
  activationOverrides: {},
};

export const userActivationToggleStateAtom = atom<UserActivationToggleStore>(
  initialUserActivationToggleStore,
);
