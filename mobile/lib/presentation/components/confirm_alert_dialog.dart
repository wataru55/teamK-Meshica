import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/app_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

/// キャンセルと確認の 2 アクションを持つ alert dialog。
///
/// 共通レイアウトは `AppAlertDialog` を使い、このファイルでは
/// 2 ボタン構成だけを組み立てる。
class ConfirmAlertDialogSheet extends StatelessWidget {
  const ConfirmAlertDialogSheet({
    required this.title,
    required this.cancelLabel,
    required this.onCancelPressed,
    required this.confirmLabel,
    required this.onConfirmPressed,
    this.message,
    this.leading,
    this.isConfirmLoading = false,
    super.key,
  });

  factory ConfirmAlertDialogSheet.error({
    required String title,
    required String cancelLabel,
    required VoidCallback onCancelPressed,
    required String confirmLabel,
    required VoidCallback onConfirmPressed,
    String? message,
    bool isConfirmLoading = false,
    Key? key,
  }) {
    return ConfirmAlertDialogSheet(
      key: key,
      title: title,
      message: message,
      cancelLabel: cancelLabel,
      onCancelPressed: onCancelPressed,
      confirmLabel: confirmLabel,
      onConfirmPressed: onConfirmPressed,
      isConfirmLoading: isConfirmLoading,
      leading: const AlertDialogStatusIcon(),
    );
  }

  final String title;
  final String? message;
  final String cancelLabel;
  final VoidCallback onCancelPressed;
  final String confirmLabel;
  final VoidCallback onConfirmPressed;
  final Widget? leading;
  final bool isConfirmLoading;

  @override
  Widget build(BuildContext context) {
    return AppAlertDialog(
      title: title,
      message: message,
      leading: leading,
      actions: [
        Row(
          children: [
            Expanded(
              child: AlertDialogSecondaryButton(
                label: cancelLabel,
                onPressed: isConfirmLoading ? null : onCancelPressed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: confirmLabel,
                onPressed: onConfirmPressed,
                isLoading: isConfirmLoading,
                height: 56,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

@Preview(name: 'Confirm Alert Dialog')
Widget confirmAlertDialogPreview() {
  return AppAlertDialogPreviewFrame(
    child: ConfirmAlertDialogSheet.error(
      title: t.preview.alertDialog.title,
      message: t.preview.alertDialog.subtitle,
      cancelLabel: t.preview.confirmAlertDialog.cancel,
      onCancelPressed: _previewNoop,
      confirmLabel: t.preview.confirmAlertDialog.confirm,
      onConfirmPressed: _previewNoop,
    ),
  );
}

void _previewNoop() {}
