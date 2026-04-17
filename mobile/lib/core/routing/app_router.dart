import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meshica_mobile_app/core/routing/app_route_paths.dart';
import 'package:meshica_mobile_app/pages/chat_page.dart';
import 'package:meshica_mobile_app/pages/history_page.dart';
import 'package:meshica_mobile_app/pages/home_page.dart';
import 'package:meshica_mobile_app/pages/login_page.dart';
import 'package:meshica_mobile_app/pages/matchmaking_page.dart';
import 'package:meshica_mobile_app/pages/profile_edit_page.dart';
import 'package:meshica_mobile_app/pages/profile_page.dart';
import 'package:meshica_mobile_app/presentation/components/main_tab_scaffold.dart';

part 'app_router_login_routes.dart';
part 'app_router_main_shell.dart';
part 'app_router_main_tab_routes.dart';
part 'app_router_profile_chat_routes.dart';
part 'app_router.g.dart';

// ルーターのエントリーポイント。
// 実際のRoute定義は役割ごとのpartファイルに分割して可読性を保つ。
final GoRouter appRouter = GoRouter(
  routes: $appRoutes,
  initialLocation: AppRoutePaths.login,
);
