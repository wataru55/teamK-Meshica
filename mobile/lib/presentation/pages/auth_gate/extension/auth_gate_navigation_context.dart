import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/state/auth_gate_state.dart';

/// `AuthGate` の解決済み状態から次の route へ遷移する拡張です。
extension AuthGateNavigationContext on BuildContext {
  void navigateIfAuthGateResolved(AuthGateState state) {
    final void Function(BuildContext)? routeAction = switch (state.phase) {
      AuthGatePhase.authenticated => const HomeTabRoute().go,
      AuthGatePhase.unauthenticated => const LoginRoute().go,
      AuthGatePhase.checkingSession ||
      AuthGatePhase.refreshing ||
      AuthGatePhase.failure => null,
    };
    if (routeAction == null) {
      return;
    }

    final context = this;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) {
        return;
      }

      routeAction(context);
    });
  }
}
