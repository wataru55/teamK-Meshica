import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/app_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

/// 1 アクションだけを持つ alert dialog。
///
/// 確認ボタンひとつで閉じる用途を担当する。
class AlertDialogSheet extends StatelessWidget {
  const AlertDialogSheet({
    required this.title,
    required this.actionLabel,
    required this.onActionPressed,
    this.message,
    this.leading,
    this.isLoading = false,
    super.key,
  });

  factory AlertDialogSheet.error({
    required String title,
    required String actionLabel,
    required VoidCallback onActionPressed,
    String? message,
    bool isLoading = false,
    Key? key,
  }) {
    return AlertDialogSheet(
      key: key,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      isLoading: isLoading,
      leading: const AlertDialogStatusIcon(),
    );
  }

  final String title;
  final String? message;
  final String actionLabel;
  final VoidCallback onActionPressed;
  final Widget? leading;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppAlertDialog(
      title: title,
      message: message,
      leading: leading,
      actions: [
        PrimaryButton(
          label: actionLabel,
          onPressed: onActionPressed,
          isLoading: isLoading,
        ),
      ],
    );
  }
}

@Preview(name: 'Alert Dialog')
Widget alertDialogPreview() {
  return AppAlertDialogPreviewFrame(
    child: AlertDialogSheet.error(
      title: t.preview.alertDialog.title,
      message: t.preview.alertDialog.subtitle,
      actionLabel: t.common.confirm,
      onActionPressed: _previewNoop,
    ),
  );
}

void _previewNoop() {}
