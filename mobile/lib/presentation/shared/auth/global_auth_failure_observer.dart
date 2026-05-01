import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/logout_action.dart';

/// 認証付き Provider の `AuthException` を検知し、再ログインへ戻す observer です。
final class GlobalAuthFailureObserver extends ProviderObserver {
  bool _isHandling = false;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (_isExplicitLogoutAction(context.provider)) {
      return;
    }

    if (error is AuthException) {
      _handle(context.container);
    }
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (_isExplicitLogoutAction(context.provider)) {
      return;
    }

    final error = _extractAsyncError(newValue);
    if (error is AuthException) {
      _handle(context.container);
    }
  }

  Object? _extractAsyncError(Object? value) {
    if (value is AsyncValue) {
      return value.asError?.error;
    }

    return null;
  }

  bool _isExplicitLogoutAction(Object? provider) {
    return provider == logoutActionProvider;
  }

  void _handle(ProviderContainer container) {
    if (_isHandling || container.read(authSessionControllerProvider) == null) {
      return;
    }

    _isHandling = true;
    unawaited(_clearSessionAndNavigate(container));
  }

  Future<void> _clearSessionAndNavigate(ProviderContainer container) async {
    try {
      try {
        await container.read(logoutUseCaseProvider).execute();
      } on Exception {
        // session invalid 時は再ログイン復帰を優先し、local 削除失敗でも画面状態は破棄する。
      }
      container.read(authSessionControllerProvider.notifier).clear();

      final context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) {
        return;
      }
      const LoginRoute().go(context);
    } finally {
      _isHandling = false;
    }
  }
}
