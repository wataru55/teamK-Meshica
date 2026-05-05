import { z } from "zod";

const nonEmptyTextSchema = z.string().trim().min(1);

export const searchBySchema = z.enum(["userId", "email", "name"]);
export type SearchBy = z.infer<typeof searchBySchema>;

export const actionableUserStatusSchema = z.enum(["active", "inactive"]);
export type ActionableUserStatus = z.infer<typeof actionableUserStatusSchema>;

export const userStatusSchema = z.union([
  actionableUserStatusSchema,
  z.literal("unknown"),
]);
export type UserStatus = z.infer<typeof userStatusSchema>;

export const userNameSchema = z
  .string()
  .trim()
  .min(1, "name を入力してください。")
  .max(50, "name は50文字以内で入力してください。");
export type UserName = z.infer<typeof userNameSchema>;

export const adminUserListItemSchema = z.object({
  id: nonEmptyTextSchema,
  name: userNameSchema,
  email: z.string().trim().email(),
  isActive: z.boolean(),
  organizationName: nonEmptyTextSchema.catch("-"),
  departmentNames: z.array(nonEmptyTextSchema).catch([]),
});
export const adminUsersListSchema = z.array(adminUserListItemSchema);
export type AdminUserListItem = z.infer<typeof adminUserListItemSchema>;

export const userSearchInputSchema = z.discriminatedUnion("searchBy", [
  z.object({
    searchBy: z.literal("userId"),
    query: nonEmptyTextSchema,
  }),
  z.object({
    searchBy: z.literal("email"),
    query: z
      .string()
      .trim()
      .min(1, "email を入力してください。")
      .email("email の形式が正しくありません。"),
  }),
  z.object({
    searchBy: z.literal("name"),
    query: userNameSchema,
  }),
]);
export type UserSearchInput = z.infer<typeof userSearchInputSchema>;

export const userSearchStateSchema = z.discriminatedUnion("mode", [
  z.object({
    mode: z.literal("all"),
  }),
  z.object({
    mode: z.literal("search"),
    query: nonEmptyTextSchema,
    searchBy: searchBySchema,
  }),
]);
export type UserSearchState = z.infer<typeof userSearchStateSchema>;

export const pendingUserActivationSchema = z.object({
  nextStatus: actionableUserStatusSchema,
  userId: nonEmptyTextSchema,
  userName: userNameSchema,
});
export type PendingUserActivation = z.infer<typeof pendingUserActivationSchema>;

export const userActivationOverridesSchema = z.record(
  z.string(),
  actionableUserStatusSchema,
);
export type UserActivationOverrides = z.infer<
  typeof userActivationOverridesSchema
>;
