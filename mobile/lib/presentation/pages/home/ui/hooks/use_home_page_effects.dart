import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/app_success_snack_bar.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_state.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/matchmaking_start_action_provider.dart';

/// `HomePage` の初回ロードと、待機状態に応じた自動遷移を扱う hook です。
VoidCallback useHomePageEffects({
  required BuildContext context,
  required WidgetRef ref,
  required HomePageState? pageData,
}) {
  // 自動遷移の多重実行を防ぐため、ビルドをまたいで実行済み状態を保持する。
  final hasTriggeredWaitingRedirect = useRef(false);

  void redirectToMatchmaking() {
    if (hasTriggeredWaitingRedirect.value ||
        !context.mounted ||
        !_isHomeRouteCurrent(context)) {
      return;
    }

    hasTriggeredWaitingRedirect.value = true;
    unawaited(const MatchmakingRoute().push<void>(context));
  }

  Future<void> openMatchmakingFromCta() async {
    if (!context.mounted) {
      return;
    }

    final canStart = await ref
        .read(ensureMatchmakingLocationPermissionActionProvider.notifier)
        .run();
    if (!canStart || !context.mounted) {
      return;
    }

    hasTriggeredWaitingRedirect.value = true;
    unawaited(const MatchmakingRoute().push<void>(context));
  }

  void scheduleWaitingRedirect({bool resetTriggeredWhenHome = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) {
        return;
      }

      if (resetTriggeredWhenHome && _isHomeRouteCurrent(context)) {
        hasTriggeredWaitingRedirect.value = false;
      }

      redirectToMatchmaking();
    });
  }

  void scheduleBuddyFailedSnackBar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) {
        return;
      }

      showAppSuccessSnackBar(
        context,
        message: context.t.home.buddy.failed,
        variant: AppSuccessSnackBarVariant.error,
      );
    });
  }

  // 状態変化に伴う画面遷移は listen に寄せ、build 中の直接遷移を避ける。
  ref.listen<AsyncValue<HomePageState>>(
    homePageControllerProvider,
    (previous, next) {
      final previousState = previous?.asData?.value;
      final nextState = next.asData?.value;
      if (nextState == null) {
        return;
      }

      final previousBuddyStatus = previousState?.activityStatus.myBuddy.status;
      final nextBuddyStatus = nextState.activityStatus.myBuddy.status;
      if (previousBuddyStatus != MyBuddyStatus.failed &&
          nextBuddyStatus == MyBuddyStatus.failed) {
        scheduleBuddyFailedSnackBar();
      }

      if (!nextState.shouldRedirectToMatchmaking) {
        hasTriggeredWaitingRedirect.value = false;
        return;
      }

      if (hasTriggeredWaitingRedirect.value) {
        return;
      }

      scheduleWaitingRedirect();
    },
  );

  useEffect(() {
    if (pageData?.shouldRedirectToMatchmaking ?? false) {
      // 現在タブの再タップで /home に戻された場合も、待機画面へ戻す。
      scheduleWaitingRedirect(resetTriggeredWhenHome: true);
    }

    return null;
  });

  // 初回表示時に controller へ読み込みを依頼する。
  useEffect(() {
    final controller = ref.read(homePageControllerProvider.notifier);
    Future<void>(() async {
      await controller.load();
    });
    return null;
  }, const []);

  return () => unawaited(openMatchmakingFromCta());
}

bool _isHomeRouteCurrent(BuildContext context) {
  if (rootNavigatorKey.currentState?.canPop() ?? false) {
    return false;
  }

  return ModalRoute.of(context)?.isCurrent ?? true;
}
