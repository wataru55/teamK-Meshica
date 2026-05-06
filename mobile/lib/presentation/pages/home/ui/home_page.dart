import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/app_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_success_snack_bar.dart';
import 'package:meshica_mobile_app/presentation/components/app_text_field.dart';
import 'package:meshica_mobile_app/presentation/components/confirm_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/error_state_view.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/extension/widget_ref_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/home/extension/home_page_state_badge_text.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/buddy_card_action_providers.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/buddy_view_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/buddy_view_state.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/matchmaking_start_action_provider.dart';
import 'package:meshica_mobile_app/presentation/pages/home/ui/hooks/use_home_page_effects.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:rive/rive.dart' as rive;

part 'components/buddy_invite_dialogs.dart';
part 'components/home_page_content.dart';
part 'components/home_page_layout_metrics.dart';
part 'components/home_page_matching_start_button.dart';
part 'components/home_page_matching_start_cta_effects.dart';
part 'components/home_page_matching_start_cta_face.dart';
part 'components/home_page_matching_start_cta_mascot.dart';
part 'components/home_page_matching_start_speech_bubble.dart';

/// ホーム画面全体のレイアウトと主要セクションの並びを構成するページです。
class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  static const _horizontalPadding = 24.0;
  static const _maxContentWidth = 448.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Riverpod の AsyncValue を監視し、表示内容と遷移判定の入力にする。
    final controllerProvider = homePageControllerProvider;
    final pageState = ref.watch(controllerProvider);
    final matchStartPermissionAction = ref.watch(
      ensureMatchmakingLocationPermissionActionProvider,
    );

    final pageData = pageState.asData?.value;

    final onMatchStartTap = useHomePageEffects(
      context: context,
      ref: ref,
      pageData: pageData,
    );
    ref.handleAsyncValue<void>(
      context,
      deleteMyBuddyActionProvider,
      onError: (context, _, _) => showAppSuccessSnackBar(
        context,
        message: context.t.home.buddy.unlinkFailed,
        variant: AppSuccessSnackBarVariant.error,
      ),
      showDefaultErrorDialog: false,
    );
    ref.handleAsyncValue<void>(
      context,
      ensureMatchmakingLocationPermissionActionProvider,
      onError: (context, error, _) => showAppSuccessSnackBar(
        context,
        message: _matchStartLocationErrorMessage(context, error),
        variant: AppSuccessSnackBarVariant.error,
      ),
      showDefaultErrorDialog: false,
    );

    final pageContent = pageState.when(
      loading: () => _HomeProgressState(message: context.t.home.loadingStatus),
      error: (error, _) => ErrorStateView(
        error: error,
        onPressed: () async => ref.read(controllerProvider.notifier).retry(),
      ),
      data: (data) {
        if (data.matchmakingStatus == MatchmakingStatus.waiting) {
          return _HomeProgressState(message: context.t.home.redirecting);
        }

        return _HomePageContent(
          badgeText: data.waitingCountText,
          badgeStatusText: data.badgeStatusText,
          myBuddy: data.activityStatus.myBuddy,
          onMatchStartTap: matchStartPermissionAction.isLoading
              ? null
              : onMatchStartTap,
        );
      },
    );

    final showsStandaloneError = pageState.hasError;

    if (showsStandaloneError) {
      return Scaffold(body: pageContent);
    }

    final colors = context.appColors;

    return Scaffold(
      body: MeshicaGradientBackground(
        child: Stack(
          children: [
            Positioned(
              top: 132,
              left: -76,
              child: AmbientGlow(
                size: 208,
                color: colors.heroGlow.withValues(alpha: 0.14),
              ),
            ),
            Positioned(
              top: 332,
              right: -92,
              child: AmbientGlow(
                size: 240,
                color: colors.heroGlow.withValues(alpha: 0.14),
              ),
            ),
            SafeArea(child: pageContent),
          ],
        ),
      ),
    );
  }
}

String _matchStartLocationErrorMessage(BuildContext context, Object error) {
  return switch (error) {
    DeviceLocationException(
      reason: DeviceLocationFailureReason.serviceDisabled,
    ) =>
      context.t.matchmaking.error.locationServiceDisabledDescription,
    DeviceLocationException(reason: DeviceLocationFailureReason.timeout) =>
      context.t.matchmaking.error.locationTimeoutDescription,
    _ => context.t.matchmaking.error.locationPermissionDescription,
  };
}

class _HomeProgressState extends StatelessWidget {
  const _HomeProgressState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.backgroundTop.withValues(alpha: 0.84),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: colors.brandPrimary.withValues(alpha: 0.08),
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.heading.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(colors.brandPrimary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.heading,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomePageContent extends StatelessWidget {
  const _HomePageContent({
    required this.badgeText,
    required this.badgeStatusText,
    required this.myBuddy,
    required this.onMatchStartTap,
  });

  final String badgeText;
  final String badgeStatusText;
  final MyBuddy myBuddy;
  final VoidCallback? onMatchStartTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = _HomePageLayoutMetrics.fromConstraints(
          constraints,
          horizontalPadding: HomePage._horizontalPadding,
          maxContentWidth: HomePage._maxContentWidth,
        );

        final content = Padding(
          padding: EdgeInsets.fromLTRB(
            HomePage._horizontalPadding,
            metrics.topPadding,
            HomePage._horizontalPadding,
            metrics.bottomPadding,
          ),
          child: Center(
            child: SizedBox(
              width: metrics.contentWidth,
              height: metrics.contentHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroCopy(
                    metrics: metrics,
                    badgeText: badgeText,
                    badgeStatusText: badgeStatusText,
                  ),
                  Flexible(
                    child: _MatchingStartCta(
                      metrics: metrics,
                      onTap: onMatchStartTap,
                    ),
                  ),
                  _BuddyCard(
                    metrics: metrics,
                    myBuddy: myBuddy,
                    isEnabled: true,
                  ),
                ],
              ),
            ),
          ),
        );

        return content;
      },
    );
  }
}
