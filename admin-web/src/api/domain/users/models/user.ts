import { z } from "zod";

const nonEmptyTextSchema = z.string().trim().min(1);

export const userIdSchema = nonEmptyTextSchema;

export const usersListItemSchema = z.object({
  departmentNames: z.array(nonEmptyTextSchema).catch([]),
  email: z.string().trim().email(),
  id: nonEmptyTextSchema,
  isActive: z.boolean(),
  name: nonEmptyTextSchema,
  organizationName: nonEmptyTextSchema.catch("-"),
});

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

export type UserListItem = z.infer<typeof usersListItemSchema>;
export type UserSearchInput = z.infer<typeof userSearchInputSchema>;
