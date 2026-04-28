import { describe, expect, it } from "vitest";

import { LogoutAuthUseCase } from "./logoutAuth";

describe("LogoutAuthUseCase", () => {
  it("[正常系] sessionとtransactionの削除指示を返す", () => {
    const useCase = new LogoutAuthUseCase();

    expect(useCase.execute()).toEqual({
      clearSession: true,
      clearTransaction: true,
    });
  });
});
