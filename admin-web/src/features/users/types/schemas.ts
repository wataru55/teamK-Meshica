import { z } from "zod";

const nonEmptyTextSchema = z.string().trim().min(1);

export const searchBySchema = z.enum(["email", "name"]);
export const userStatusSchema = z.enum(["active", "inactive", "unknown"]);
export const actionableUserStatusSchema = z.enum(["active", "inactive"]);

export const adminUserListItemSchema = z.object({
  departmentNames: z.array(nonEmptyTextSchema).catch([]),
  email: z.string().trim().email(),
  id: nonEmptyTextSchema,
  name: nonEmptyTextSchema,
  organizationName: nonEmptyTextSchema.catch("-"),
});

export const adminUsersListSchema = z.array(adminUserListItemSchema);

export const userSearchInputSchema = z.discriminatedUnion("searchBy", [
  z.object({
    query: nonEmptyTextSchema,
    searchBy: z.literal("userId"),
  }),
  z.object({
    query: z
      .string()
      .trim()
      .min(1, "email を入力してください。")
      .email("email の形式が正しくありません。"),
    searchBy: z.literal("email"),
  }),
  z.object({
    query: nonEmptyTextSchema,
    searchBy: z.literal("name"),
  }),
]);

export const pendingUserActivationSchema = z.object({
  nextStatus: actionableUserStatusSchema,
  userId: nonEmptyTextSchema,
  userName: nonEmptyTextSchema,
});
