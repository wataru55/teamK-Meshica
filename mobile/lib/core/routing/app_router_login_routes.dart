part of 'app_router.dart';

// ログイン導線。
// 未認証ユーザーが最初に到達する画面を定義する。
@TypedGoRoute<LoginRoute>(path: AppRoutePaths.login)
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const LoginPage();
  }
}
