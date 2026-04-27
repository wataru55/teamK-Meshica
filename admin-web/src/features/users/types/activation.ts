import type { z } from "zod";

import type {
  actionableUserStatusSchema,
  pendingUserActivationSchema,
  userStatusSchema,
} from "./schemas";

export type UserStatus = z.infer<typeof userStatusSchema>;
export type ActionableUserStatus = z.infer<typeof actionableUserStatusSchema>;
export type UserActivationOverrides = Record<string, ActionableUserStatus>;
export type PendingUserActivation = z.infer<typeof pendingUserActivationSchema>;
