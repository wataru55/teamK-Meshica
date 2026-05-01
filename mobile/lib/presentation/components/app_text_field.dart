import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// Figma の単一行入力欄をもとにした共通テキストフィールド。
///
/// `controller` と `focusNode` を外から受け取れるため、`flutter_hooks` の
/// `useTextEditingController` や `useFocusNode` と自然に組み合わせられる。
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.hintText,
    this.label,
    this.controller,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.onTap,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.height = _defaultFieldHeight,
    super.key,
  }) : assert(height > 0, 'height must be greater than 0'),
       assert(
         keyboardType != TextInputType.multiline,
         'AppTextField is a single-line field.',
       ),
       assert(
         textInputAction != TextInputAction.newline,
         'AppTextField is a single-line field.',
       );

  final String hintText;
  final String? label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onTap;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final double height;

  static const _defaultFieldHeight = 64.0;
  static const _labelSpacing = 8.0;
  static const _supportingTextSpacing = 8.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labelStyle =
        Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.brandPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ) ??
        TextStyle(
          color: colors.brandPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        );
    final helperStyle =
        Theme.of(context).textTheme.bodySmall?.copyWith(
          color: colors.fieldHint,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ) ??
        TextStyle(
          color: colors.fieldHint,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.35,
        );
    final errorStyle = helperStyle.copyWith(
      color: colors.statusDangerForeground,
    );
    final supportingText = errorText ?? helperText;
    final supportingStyle = errorText != null ? errorStyle : helperStyle;

    final decoration = InputDecoration(
      hintText: hintText,
      contentPadding: EdgeInsets.symmetric(
        horizontal: _scaleFromBase(24),
        vertical: _scaleFromBase(20),
      ),
      prefixIcon: _buildDecoratedIcon(colors, prefixIcon, isLeading: true),
      suffixIcon: _buildDecoratedIcon(colors, suffixIcon),
      prefixIconConstraints: BoxConstraints(
        minWidth: _scaleFromBase(52),
        minHeight: height,
      ),
      suffixIconConstraints: BoxConstraints(
        minWidth: _scaleFromBase(52),
        minHeight: height,
      ),
    );

    final field = SizedBox(
      height: height,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        validator: validator,
        enabled: enabled,
        readOnly: readOnly,
        obscureText: obscureText,
        autocorrect: autocorrect,
        enableSuggestions: enableSuggestions,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        autofillHints: autofillHints,
        inputFormatters: inputFormatters,
        maxLines: 1,
        style: Theme.of(context).textTheme.bodyLarge,
        textAlignVertical: TextAlignVertical.center,
        decoration: decoration,
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        onTap: onTap,
      ),
    );

    if (label == null && supportingText == null) {
      return field;
    }

    final children = <Widget>[];

    if (label != null) {
      children
        ..add(Text(label!, style: labelStyle))
        ..add(const SizedBox(height: _labelSpacing));
    }

    children.add(field);

    if (supportingText != null) {
      children
        ..add(const SizedBox(height: _supportingTextSpacing))
        ..add(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _scaleFromBase(24)),
            child: Text(
              supportingText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: supportingStyle,
            ),
          ),
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget? _buildDecoratedIcon(
    AppColorTokens colors,
    Widget? icon, {
    bool isLeading = false,
  }) {
    if (icon == null) {
      return null;
    }

    return Padding(
      padding: EdgeInsets.only(
        left: _scaleFromBase(isLeading ? 18 : 10),
        right: _scaleFromBase(isLeading ? 10 : 18),
        top: _scaleFromBase(_supportingTextSpacing),
        bottom: _scaleFromBase(_supportingTextSpacing),
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          color: colors.fieldIcon,
          size: math.max(18, _scaleFromBase(22)),
        ),
        child: icon,
      ),
    );
  }

  double _scaleFromBase(double value) {
    return height * (value / _defaultFieldHeight);
  }
}

// Previews

class _AppTextFieldPreviewFrame extends StatelessWidget {
  const _AppTextFieldPreviewFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.backgroundTop, colors.backgroundBottom],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'App Text Field')
Widget appTextFieldPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: _AppTextFieldPreviewFrame(
      child: AppTextField(
        hintText: t.preview.appTextField.emailHint,
        prefixIcon: const Icon(Icons.mail_outline_rounded),
        height: 64,
      ),
    ),
  );
}

@Preview(name: 'App Text Field With Label')
Widget appTextFieldWithLabelPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: _AppTextFieldPreviewFrame(
      child: AppTextField(
        label: t.preview.appTextField.emailLabel,
        hintText: t.preview.appTextField.emailHint,
        prefixIcon: const Icon(Icons.mail_outline_rounded),
        helperText: t.preview.appTextField.emailHelper,
        height: 48,
      ),
    ),
  );
}
