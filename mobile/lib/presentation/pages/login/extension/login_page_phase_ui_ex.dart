import 'package:flutter/widgets.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';

/// `LoginPagePhase` から画面表示用の状態文言を解決する拡張です。
extension LoginPagePhaseUIEx on LoginPagePhase {
  String? statusMessage(BuildContext context) {
    return switch (this) {
      LoginPagePhase.starting => context.t.login.status.starting,
      LoginPagePhase.redirecting => context.t.login.status.redirecting,
      LoginPagePhase.completing => context.t.login.status.completing,
      LoginPagePhase.success => context.t.login.status.success,
      LoginPagePhase.idle ||
      LoginPagePhase.validating ||
      LoginPagePhase.failure => null,
    };
  }
}
