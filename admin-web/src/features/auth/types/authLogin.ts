import { z } from "zod";

export const adminLoginEmailSchema = z
  .string()
  .trim()
  .min(1, "メールアドレスを入力してください。")
  .max(254, "メールアドレスは254文字以内で入力してください。")
  .email("メールアドレスの形式が正しくありません。");

export type AdminLoginEmail = z.infer<typeof adminLoginEmailSchema>;
