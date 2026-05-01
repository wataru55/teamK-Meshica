import { describe, expect, it } from "vitest";

import { UsersInputError } from "./errors";

describe("UsersInputError", () => {
  it("[正常系] users入力エラー用のnameを設定する", () => {
    const error = new UsersInputError("invalid user input");

    expect(error).toBeInstanceOf(Error);
    expect(error.name).toBe("UsersInputError");
    expect(error.message).toBe("invalid user input");
  });
});
