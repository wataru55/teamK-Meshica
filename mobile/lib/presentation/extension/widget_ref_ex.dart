import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_success_snack_bar.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';

/// `AsyncValue` を使う一過性アクションの UI ハンドリング拡張です。
extension WidgetRefEx on WidgetRef {
  /// loading 後の success / error を監視し、遷移やエラー表示をまとめて実行します。
  void handleAsyncValue<T>(
    BuildContext context,
    ProviderListenable<AsyncValue<T>> provider, {
    void Function(BuildContext context, T value)? complete,
    String? completeMessage,
    String? errorTitle,
    String? errorActionLabel,
  }) {
    listen<AsyncValue<T>>(provider, (previous, next) {
      final wasLoading = previous?.isLoading ?? false;
      if (!wasLoading) {
        return;
      }

      switch (next) {
        case AsyncData<T>(:final value):
          if (!context.mounted) {
            return;
          }
          if (completeMessage != null) {
            showAppSuccessSnackBar(context, message: completeMessage);
          }
          complete?.call(context, value);
        case AsyncError<T>(:final error):
          if (!context.mounted) {
            return;
          }
          unawaited(
            showAlertDialog<void>(
              context: context,
              dialog: AlertDialogSheet.error(
                title: errorTitle ?? context.t.common.errorTitle,
                message: resolveErrorMessage(error),
                actionLabel: errorActionLabel ?? context.t.common.ok,
                onActionPressed: () => Navigator.of(
                  context,
                  rootNavigator: true,
                ).pop(),
              ),
            ),
          );
        case _:
          break;
      }
    });
  }
}
