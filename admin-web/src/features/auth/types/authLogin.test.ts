import { describe, expect, it } from "vitest";

import { adminLoginEmailSchema } from "./authLogin";

describe("adminLoginEmailSchema", () => {
  it("[正常系] 前後の空白を取り除いたemailを返す", () => {
    expect(adminLoginEmailSchema.parse("  admin@example.com  ")).toBe(
      "admin@example.com",
    );
  });

  it("[異常系] 空文字を拒否する", () => {
    const result = adminLoginEmailSchema.safeParse("   ");

    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe(
      "メールアドレスを入力してください。",
    );
  });

  it("[異常系] email形式でない文字列を拒否する", () => {
    const result = adminLoginEmailSchema.safeParse("not-an-email");

    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe(
      "メールアドレスの形式が正しくありません。",
    );
  });
});
