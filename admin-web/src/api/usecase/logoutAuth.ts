type LogoutAdminAuthResult = {
  clearSession: true;
  clearTransaction: true;
};

export class LogoutAuthUseCase {
  execute(): LogoutAdminAuthResult {
    return {
      clearSession: true,
      clearTransaction: true,
    };
  }
}
