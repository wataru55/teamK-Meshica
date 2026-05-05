import { describe, expect, it } from "vitest";

import {
  adminUserListItemSchema,
  userNameSchema,
  userSearchInputSchema,
  userSearchStateSchema,
} from "./schemas";

describe("adminUserListItemSchema", () => {
  it("[正常系] emailに空白を含むAdminUserListItemのスキーマをparseする", () => {
    expect(
      adminUserListItemSchema.parse({
        id: "user-1",
        name: "飯河 太郎",
        email: "　meshica.taro@example.com ",
        isActive: true,
        organizationName: "Meshica",
        departmentNames: ["CyberAgent", "AI Shift"],
      }),
    ).toEqual({
      id: "user-1",
      name: "飯河 太郎",
      email: "meshica.taro@example.com",
      isActive: true,
      organizationName: "Meshica",
      departmentNames: ["CyberAgent", "AI Shift"],
    });
  });

  it("[正常系] OrganizationNameが空文字列の場合は-になる", () => {
    const result = adminUserListItemSchema.safeParse({
      id: "user-1",
      name: "飯河 太郎",
      email: "meshica.taro@example.com",
      isActive: true,
      organizationName: "",
      departmentNames: ["CyberAgent", "AI Shift"],
    });

    expect(result.data?.organizationName).toBe("-");
  });

  it("[正常系] 記号を含むAdminUserListItemのnameをparseする", () => {
    expect(
      adminUserListItemSchema.parse({
        id: "user-1",
        name: "soma_yamato",
        email: "meshica.taro@example.com",
        isActive: true,
        organizationName: "Meshica",
        departmentNames: ["CyberAgent", "AI Shift"],
      }).name,
    ).toBe("soma_yamato");
  });

  it("[異常系] 空のnameはエラーになる", () => {
    const result = adminUserListItemSchema.safeParse({
      id: "user-1",
      name: "",
      email: "meshica.taro@example.com",
      isActive: true,
      organizationName: "Meshica",
      departmentNames: ["CyberAgent", "AI Shift"],
    });

    expect(result.success).toBe(false);
  });
});

describe("userNameSchema", () => {
  it("[正常系] 前後の空白を除去してnameを parse する", () => {
    expect(userNameSchema.parse("  soma_yamato  ")).toBe("soma_yamato");
  });

  it("[異常系] 50文字を超えるnameはエラーになる", () => {
    const result = userNameSchema.safeParse("a".repeat(51));

    expect(result.success).toBe(false);

    if (result.success) {
      throw new Error("expected invalid name input");
    }

    expect(result.error.issues[0]?.message).toBe(
      "name は50文字以内で入力してください。",
    );
  });
});

describe("userSearchInputSchema", () => {
  it("[正常系] userIdの前後の空白を除去する", () => {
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

  it("[異常系] userIdが空文字列はエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "",
      searchBy: "userId",
    });

    expect(result.success).toBe(false);
  });

  it("[正常系] emailの前後の空白を除去する", () => {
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

  it("[異常系] @が含まれていないemailはエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "invalid-email",
      searchBy: "email",
    });

    expect(result.success).toBe(false);

    if (result.success) {
      throw new Error("expected invalid email search input");
    }

    expect(result.error.issues[0]?.message).toBe(
      "email の形式が正しくありません。",
    );
  });

  it("[異常系] emailが空文字列はエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "",
      searchBy: "email",
    });

    expect(result.success).toBe(false);
  });

  it("[異常系] ダブルクオーテーションが含まれる悪意のあるemailはエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: 'test@example.com" console.log("Hello, world!");',
      searchBy: "email",
    });

    expect(result.success).toBe(false);
  });

  it("[正常系] nameの前後の空白を除去する", () => {
    expect(
      userSearchInputSchema.parse({
        query: "  Meshica Taro  ",
        searchBy: "name",
      }),
    ).toEqual({
      query: "Meshica Taro",
      searchBy: "name",
    });
  });

  it("[異常系] nameが空文字列はエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "",
      searchBy: "name",
    });

    expect(result.success).toBe(false);
  });

  it("[正常系] 記号を含むname検索を許可する", () => {
    expect(
      userSearchInputSchema.parse({
        query: '  Meshica_Taro"  ',
        searchBy: "name",
      }),
    ).toEqual({
      query: 'Meshica_Taro"',
      searchBy: "name",
    });
  });

  it("[異常系] 50文字を超えるnameはエラーになる", () => {
    const result = userSearchInputSchema.safeParse({
      query: "a".repeat(51),
      searchBy: "name",
    });

    expect(result.success).toBe(false);
  });
});

describe("userSearchStateSchema", () => {
  it("[正常系] allモードの状態を parse する", () => {
    expect(
      userSearchStateSchema.parse({
        mode: "all",
      }),
    ).toEqual({
      mode: "all",
    });
  });

  it("[正常系] searchモードの状態を parse する", () => {
    expect(
      userSearchStateSchema.parse({
        mode: "search",
        query: "Meshica Taro",
        searchBy: "name",
      }),
    ).toEqual({
      mode: "search",
      query: "Meshica Taro",
      searchBy: "name",
    });
  });

  it("[異常系] 不正なモードはエラーになる", () => {
    const result = userSearchStateSchema.safeParse({
      mode: "invalid",
    });

    expect(result.success).toBe(false);
  });
});
