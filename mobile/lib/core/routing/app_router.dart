import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/core/routing/app_route_paths.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/presentation/components/main_tab_scaffold.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/ui/auth_gate_page.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/page/chat_page.dart';
import 'package:meshica_mobile_app/presentation/pages/developer/ui/page/developer_screen.dart';
import 'package:meshica_mobile_app/presentation/pages/history/ui/history_page.dart';
import 'package:meshica_mobile_app/presentation/pages/home/ui/home_page.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/login_page.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/ui/matchmaking_page.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/ui/page/profile_page.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/ui/page/profile_edit_page.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_lifecycle.dart';

part 'app_router.g.dart';
part 'app_router_main_shell.dart';
part 'app_router_main_tab_routes.dart';
part 'app_router_top_level_routes.dart';

// ルーターのエントリーポイント。
// 実際のRoute定義は階層と役割ごとのpartファイルに分割して可読性を保つ。
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  routes: $appRoutes,
  initialLocation: AppRoutePaths.authGate,
);
