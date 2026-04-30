import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/error_state_view.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/extension/auth_gate_navigation_context.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/state/auth_gate_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/state/auth_gate_state.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// アプリ初期表示で認証状態を判定し、ログイン前後の route へ振り分けるページです。
class AuthGatePage extends ConsumerWidget {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gateState = ref.watch(authGateControllerProvider);

    return gateState.when(
      loading: () =>
          _AuthGateProgress(message: context.t.authGate.checkingSession),
      error: (error, _) => ErrorStateView(
        error: error,
        titleOverride: context.t.authGate.failureTitle,
        contentOverride: context.t.authGate.failureMessage,
        onPressed: () async =>
            ref.read(authGateControllerProvider.notifier).retry(),
      ),
      data: (state) {
        context.navigateIfAuthGateResolved(state);

        return switch (state.phase) {
          AuthGatePhase.checkingSession => _AuthGateProgress(
            message: context.t.authGate.checkingSession,
          ),
          AuthGatePhase.refreshing => _AuthGateProgress(
            message: context.t.authGate.refreshing,
          ),
          AuthGatePhase.authenticated => _AuthGateProgress(
            message: context.t.authGate.authenticated,
          ),
          AuthGatePhase.unauthenticated => _AuthGateProgress(
            message: context.t.authGate.unauthenticated,
          ),
          AuthGatePhase.failure => ErrorStateView(
            error:
                state.error ??
                const UnknownDomainException(message: 'auth gate failed'),
            titleOverride: context.t.authGate.failureTitle,
            contentOverride: context.t.authGate.failureMessage,
            onPressed: () async =>
                ref.read(authGateControllerProvider.notifier).retry(),
            secondaryLabel: context.t.authGate.loginAgain,
            secondaryIcon: Icons.login_rounded,
            onSecondaryPressed: () async =>
                ref.read(authGateControllerProvider.notifier).restartLogin(),
          ),
        };
      },
    );
  }
}

/// `AuthGate` が session 判定中に表示する進行中カードです。
class _AuthGateProgress extends StatelessWidget {
  const _AuthGateProgress({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: colors.backgroundBase,
      body: MeshicaGradientBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.backgroundTop.withValues(alpha: 0.86),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: colors.brandPrimary.withValues(alpha: 0.08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.heading.withValues(alpha: 0.06),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.t.common.brandName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.brandPrimary,
                          ),
                        ),
                        const SizedBox(height: 28),
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(
                            colors.brandPrimary,
                          ),
                          backgroundColor: colors.brandPrimary.withValues(
                            alpha: 0.14,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.heading.withValues(alpha: 0.88),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
