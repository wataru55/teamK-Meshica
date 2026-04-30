import { z } from "zod";

const nonEmptyTextSchema = z.string().trim().min(1);
const userNamePattern =
  /^[A-Za-z\u3040-\u309F\u30A0-\u30FF\u3400-\u4DBF\u4E00-\u9FFF\u3005\u3006\u30FC \u3000]+$/u;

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
  .regex(userNamePattern, "name に使用できない文字が含まれています。");
export type UserName = z.infer<typeof userNameSchema>;

export const adminUserListItemSchema = z.object({
  id: nonEmptyTextSchema,
  name: userNameSchema,
  email: z.string().trim().email(),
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
