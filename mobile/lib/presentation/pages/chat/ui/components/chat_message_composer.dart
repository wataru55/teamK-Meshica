import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_button.dart';

/// チャット画面の複数行メッセージ入力と送信操作をまとめた Widget です。
class ChatMessageComposer extends StatelessWidget {
  const ChatMessageComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onAddPressed,
    required this.onSendPressed,
    required this.messageHintText,
    this.onMessageChanged,
    this.onMessageSubmitted,
    this.sendErrorText,
    this.isAddEnabled = true,
    this.isSendEnabled = true,
    this.isInputActive = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onAddPressed;
  final VoidCallback onSendPressed;
  final String messageHintText;
  final ValueChanged<String>? onMessageChanged;
  final ValueChanged<String>? onMessageSubmitted;
  final String? sendErrorText;
  final bool isAddEnabled;
  final bool isSendEnabled;
  final bool isInputActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final composerBorderRadius = BorderRadius.circular(24);
    final composerBorder = OutlineInputBorder(
      borderRadius: composerBorderRadius,
      borderSide: BorderSide.none,
    );
    final composerFocusedBorder = OutlineInputBorder(
      borderRadius: composerBorderRadius,
      borderSide: BorderSide(color: colors.brandPrimary),
    );
    final leadingIcon = isInputActive
        ? Icons.keyboard_arrow_down_rounded
        : Icons.add_rounded;
    final leadingPressed = isInputActive ? focusNode.unfocus : onAddPressed;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        CircularIconButton(
          icon: leadingIcon,
          size: 40,
          onPressed: leadingPressed,
          enabled: isInputActive || isAddEnabled,
          keepEnabledStyle: true,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Theme(
            data: theme.copyWith(
              textTheme: theme.textTheme.copyWith(
                bodyLarge: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                  color: colors.heading,
                ),
              ),
              inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                fillColor: colors.surfaceMuted.withValues(alpha: 0.7),
                border: composerBorder,
                enabledBorder: composerBorder,
                focusedBorder: composerFocusedBorder,
                hintStyle: theme.inputDecorationTheme.hintStyle?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: colors.fieldHint,
                ),
              ),
            ),
            child: _ChatMessageField(
              controller: controller,
              focusNode: focusNode,
              hintText: messageHintText,
              errorText: sendErrorText,
              onChanged: onMessageChanged,
              onSubmitted: onMessageSubmitted,
            ),
          ),
        ),
        const SizedBox(width: 12),
        CircularIconButton(
          icon: Icons.send_rounded,
          size: 40,
          onPressed: onSendPressed,
          enabled: isSendEnabled,
          keepEnabledStyle: true,
        ),
      ],
    );
  }
}

class _ChatMessageField extends StatelessWidget {
  const _ChatMessageField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  static const _fieldMinHeight = 48.0;
  static const _fieldContentPadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 15,
  );
  static const _supportingTextSpacing = 8.0;

  @override
  Widget build(BuildContext context) {
    final field = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _fieldMinHeight),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        minLines: 1,
        maxLines: 4,
        style: Theme.of(context).textTheme.bodyLarge,
        textAlignVertical: TextAlignVertical.top,
        decoration: InputDecoration(
          hintText: hintText,
          contentPadding: _fieldContentPadding,
        ),
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
      ),
    );

    if (errorText == null) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        const SizedBox(height: _supportingTextSpacing),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            errorText!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.appColors.statusDangerForeground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
