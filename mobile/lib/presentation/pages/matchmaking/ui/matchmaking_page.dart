import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/exception/network_exception_ex.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_badge.dart';
import 'package:meshica_mobile_app/presentation/components/error_state_view.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/extension/matchmaking_page_state_layout.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_navigator.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

part 'components/matchmaking_actions.dart';
part 'components/matchmaking_avatar.dart';
part 'components/matchmaking_hero.dart';
part 'components/matchmaking_slots.dart';
part 'components/matchmaking_status.dart';
part 'components/matchmaking_waiting_canvas.dart';

/// Figma の待機画面を再現した、マッチメイキング中のメインページです。
class MatchmakingPage extends HookConsumerWidget {
  const MatchmakingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final state = ref.watch(matchmakingPageControllerProvider);
    final errorForDisplay =
        state.error ?? const UnknownDomainException(message: '');
    final isTimeoutNetworkError = switch (errorForDisplay) {
      final NetworkException error => error.isTimeoutNetworkError,
      _ => false,
    };
    final errorCopy = _MatchmakingErrorCopy.fromState(
      context,
      state,
      isTimeoutNetworkError: isTimeoutNetworkError,
    );
    final showsErrorState = switch (state.phase) {
      MatchmakingPhase.locationRequired ||
      MatchmakingPhase.locationFailure ||
      MatchmakingPhase.error => true,
      _ => false,
    };

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: colors.backgroundBase,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: const Alignment(-0.9, -1),
              end: const Alignment(0.85, 1),
              colors: [
                colors.backgroundTop,
                colors.backgroundBase,
                colors.backgroundBottom,
              ],
              stops: const [0, 0.48, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -88,
                left: -40,
                child: AmbientGlow(
                  size: 220,
                  color: colors.brandPrimary.withValues(alpha: 0.14),
                ),
              ),
              Positioned(
                right: -48,
                bottom: -72,
                child: AmbientGlow(
                  size: 236,
                  color: colors.heroGlow.withValues(alpha: 0.12),
                ),
              ),
              if (showsErrorState)
                Positioned.fill(
                  child: ErrorStateView(
                    error: errorForDisplay,
                    titleOverride: errorCopy?.title,
                    contentOverride: errorCopy?.content,
                    primaryLabel: context.t.matchmaking.error.goHome,
                    primaryIcon: Icons.home_rounded,
                    primaryIsLoading: state.isCancelling,
                    onPressed: () async {
                      await ref
                          .read(matchmakingPageControllerProvider.notifier)
                          .goHome();
                    },
                  ),
                )
              else
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: _WaitingCanvas.referenceWidth,
                              maxHeight: constraints.maxHeight - 72,
                            ),
                            child: _WaitingCanvas(
                              state: state,
                              onCancel: () {
                                ref
                                    .read(
                                      matchmakingPageControllerProvider
                                          .notifier,
                                    )
                                    .cancelMatchmaking();
                              },
                              onOpenChat: () {
                                final partyId = state.partyId;
                                if (partyId == null) {
                                  return;
                                }

                                ref
                                    .read(matchmakingPageNavigatorProvider)
                                    .openGroupChat(partyId: partyId);
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _MatchmakingErrorCopy {
  const _MatchmakingErrorCopy({required this.title, required this.content});

  final String title;
  final String content;

  static _MatchmakingErrorCopy? fromState(
    BuildContext context,
    MatchmakingPageState state, {
    required bool isTimeoutNetworkError,
  }) {
    return switch (state.phase) {
      MatchmakingPhase.locationRequired => _MatchmakingErrorCopy(
        title: context.t.matchmaking.error.locationRequiredTitle,
        content: context.t.matchmaking.error.locationRequiredDescription,
      ),
      MatchmakingPhase.locationFailure => _MatchmakingErrorCopy(
        title: context.t.matchmaking.error.locationFailureTitle,
        content: _locationFailureContent(context, state.error),
      ),
      MatchmakingPhase.error when isTimeoutNetworkError =>
        _MatchmakingErrorCopy(
          title: context.t.matchmaking.error.timeoutTitle,
          content: context.t.matchmaking.error.timeoutDescription,
        ),
      _ => null,
    };
  }

  static String _locationFailureContent(BuildContext context, Object? error) {
    return switch (error) {
      DeviceLocationException(
        reason: DeviceLocationFailureReason.permissionDenied,
      ) =>
        context.t.matchmaking.error.locationPermissionDescription,
      DeviceLocationException(
        reason: DeviceLocationFailureReason.serviceDisabled,
      ) =>
        context.t.matchmaking.error.locationServiceDisabledDescription,
      DeviceLocationException(reason: DeviceLocationFailureReason.timeout) =>
        context.t.matchmaking.error.locationTimeoutDescription,
      _ => context.t.matchmaking.error.locationUnavailableDescription,
    };
  }
}
