import { describe, expect, it } from "vitest";

import {
  userIdSchema,
  userSearchInputSchema,
  usersListItemSchema,
} from "./user";

describe("userIdSchema", () => {
  it("[正常系] 前後の空白を取り除いたuserIdを返す", () => {
    expect(userIdSchema.parse("  user-1  ")).toBe("user-1");
  });

  it("[異常系] 空文字を拒否する", () => {
    const result = userIdSchema.safeParse("   ");

    expect(result.success).toBe(false);
  });
});

describe("usersListItemSchema", () => {
  it("[正常系] usersListItemSchemaをパースする", () => {
    expect(
      usersListItemSchema.parse({
        departmentNames: ["  CyberAgent  ", "AI Shift"],
        email: "  meshica.taro@example.com  ",
        id: "  user-1  ",
        isActive: true,
        name: "  飯河 太郎  ",
        organizationName: "  Meshica  ",
      }),
    ).toEqual({
      departmentNames: ["CyberAgent", "AI Shift"],
      email: "meshica.taro@example.com",
      id: "user-1",
      isActive: true,
      name: "飯河 太郎",
      organizationName: "Meshica",
    });
  });

  it("[正常系] departmentNamesが不正の場合は空配列を返す", () => {
    expect(
      usersListItemSchema.parse({
        departmentNames: ["CyberAgent", ""],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "Meshica",
      }).departmentNames,
    ).toEqual([]);
  });

  it("[正常系] organizationNameが空の場合はハイフンを返す", () => {
    expect(
      usersListItemSchema.parse({
        departmentNames: ["CyberAgent"],
        email: "meshica.taro@example.com",
        id: "user-1",
        isActive: true,
        name: "飯河 太郎",
        organizationName: "",
      }).organizationName,
    ).toBe("-");
  });

  it("[異常系] email形式でない文字列はエラーになる", () => {
    const result = usersListItemSchema.safeParse({
      departmentNames: [],
      email: "not-an-email",
      id: "user-1",
      isActive: true,
      name: "飯河 太郎",
      organizationName: "Meshica",
    });

    expect(result.success).toBe(false);
  });

  it("[異常系] idが空のuserはエラーになる", () => {
    const result = usersListItemSchema.safeParse({
      departmentNames: [],
      email: "meshica.taro@example.com",
      id: "   ",
      isActive: true,
      name: "飯河 太郎",
      organizationName: "Meshica",
    });

    expect(result.success).toBe(false);
  });
});

describe("userSearchInputSchema", () => {
  it("[正常系] userSearchInputSchemaをパースする", () => {
    expect(
      userSearchInputSchema.parse({
        query: "  user-1  ",
        searchBy: "userId",
      }),
    ).toEqual({
      query: "user-1",
      searchBy: "userId",
    });
  });

  it("[正常系] emailをパースする", () => {
    expect(
      userSearchInputSchema.parse({
        query: "  meshica.taro@example.com  ",
        searchBy: "email",
      }),
    ).toEqual({
      query: "meshica.taro@example.com",
      searchBy: "email",
    });
  });

  it("[正常系] nameをパースする", () => {
    expect(
      userSearchInputSchema.parse({
        query: "  飯河 太郎  ",
        searchBy: "name",
      }),
    ).toEqual({
      query: "飯河 太郎",
      searchBy: "name",
    });
  });

  it("[異常系] emailをパースするときに空文字はエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "   ",
      searchBy: "email",
    });

    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe("email を入力してください。");
  });

  it("[異常系] emailをパースするときにemail形式でない文字列はエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "not-an-email",
      searchBy: "email",
    });

    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe(
      "email の形式が正しくありません。",
    );
  });

  it("[異常系] userIdをパースするときに空文字はエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "   ",
      searchBy: "userId",
    });

    expect(result.success).toBe(false);
  });

  it("[異常系] 未定義の検索種別はエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "user-1",
      searchBy: "unknown",
    });

    expect(result.success).toBe(false);
  });
});
