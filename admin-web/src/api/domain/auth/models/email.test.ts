import { describe, expect, it } from "vitest";

import { adminLoginEmailSchema } from "./email";

describe("adminLoginEmailSchema", () => {
  it("[正常系] 前後の空白を取り除いたemailを返す", () => {
    expect(adminLoginEmailSchema.parse("  admin@example.com  ")).toBe(
      "admin@example.com",
    );
  });

  it("[異常系] 空文字はエラーになる", () => {
    const result = adminLoginEmailSchema.safeParse("   ");

    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe(
      "メールアドレスを入力してください。",
    );
  });

  it("[異常系] email形式でない文字列はエラーになる", () => {
    const result = adminLoginEmailSchema.safeParse("not-an-email");

    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe(
      "メールアドレスの形式が正しくありません。",
    );
  });

  it("[異常系] 254文字を超えるemailはエラーになる", () => {
    const localPart = "a".repeat(243);
    const result = adminLoginEmailSchema.safeParse(`${localPart}@example.com`);

    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe(
      "メールアドレスは254文字以内で入力してください。",
    );
  });
});
