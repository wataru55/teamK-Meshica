import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// エラー発生時に、案内文と再試行導線をまとめて表示するビュー。
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    required this.error,
    required this.onPressed,
    this.titleOverride,
    this.contentOverride,
    this.primaryLabel,
    this.primaryIcon,
    this.primaryIsLoading = false,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondaryPressed,
    super.key,
  });

  final Object error;
  final AsyncCallback onPressed;
  final String? titleOverride;
  final String? contentOverride;
  final String? primaryLabel;
  final IconData? primaryIcon;
  final bool primaryIsLoading;
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final AsyncCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedErrorCopy = _ErrorStateCopy.fromError(error);
    final errorCopy = _ErrorStateCopy(
      title: titleOverride ?? resolvedErrorCopy.title,
      content: contentOverride ?? resolvedErrorCopy.content,
    );

    return ColoredBox(
      color: colors.backgroundBase,
      child: MeshicaGradientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final theme = Theme.of(context);
                    final isCompactHeight = constraints.maxHeight < 700;
                    final illustrationSize = math.min(
                      constraints.maxWidth * 0.58,
                      isCompactHeight ? 188.0 : 224.0,
                    );
                    final buttonWidth = math.min(constraints.maxWidth, 280.0);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(flex: 7),
                        Align(
                          child: _ErrorIllustration(size: illustrationSize),
                        ),
                        SizedBox(height: isCompactHeight ? 30 : 40),
                        Text(
                          errorCopy.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontSize: isCompactHeight ? 22 : 24,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                            color: colors.heading,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            errorCopy.content,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colors.heading.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w500,
                              height: 1.55,
                            ),
                          ),
                        ),
                        const Spacer(flex: 9),
                        Align(
                          child: SizedBox(
                            width: buttonWidth,
                            child: PrimaryButton.icon(
                              label: primaryLabel ?? '再試行',
                              icon: primaryIcon ?? Icons.refresh_rounded,
                              onPressed: onPressed,
                              isLoading: primaryIsLoading,
                              height: isCompactHeight ? 60 : 64,
                            ),
                          ),
                        ),
                        if (secondaryLabel != null &&
                            onSecondaryPressed != null) ...[
                          const SizedBox(height: 12),
                          Align(
                            child: TextButton.icon(
                              onPressed: onSecondaryPressed,
                              icon: Icon(secondaryIcon),
                              label: Text(secondaryLabel!),
                            ),
                          ),
                        ],
                        SizedBox(height: isCompactHeight ? 12 : 18),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _ErrorStateCopy {
  const _ErrorStateCopy({required this.title, required this.content});

  final String title;
  final String content;

  static const _network = _ErrorStateCopy(
    title: '通信に失敗しました',
    content: 'ネットワーク接続を確認して、もう一度お試しください。',
  );
  static const _auth = _ErrorStateCopy(
    title: 'ログインの有効期限が切れました',
    content: '再度ログインしてから、もう一度お試しください。',
  );
  static const _permission = _ErrorStateCopy(
    title: 'この操作は利用できません',
    content: 'この機能を利用する権限がありません。',
  );
  static const _notFound = _ErrorStateCopy(
    title: '情報が見つかりませんでした',
    content: '表示しようとした情報は現在利用できません。',
  );
  static const _validation = _ErrorStateCopy(
    title: '入力内容を確認してください',
    content: '入力内容に不足または誤りがあります。',
  );
  static const _domain = _ErrorStateCopy(
    title: 'この操作は完了できませんでした',
    content: '条件を確認して、もう一度お試しください。',
  );
  static const _requestCanceled = _ErrorStateCopy(
    title: '処理を中断しました',
    content: '必要であれば、もう一度操作してください。',
  );
  static const _unknown = _ErrorStateCopy(
    title: '予期しないエラーが発生しました',
    content: 'しばらくしてから、もう一度お試しください。',
  );

  static _ErrorStateCopy fromError(Object error) {
    return switch (error) {
      NetworkException _ => _network,
      AuthException _ => _auth,
      PermissionException _ => _permission,
      NotFoundException _ => _notFound,
      ValidationException _ => _validation,
      DomainException _ => _domain,
      RequestCanceledException _ => _requestCanceled,
      UnknownDomainException _ => _unknown,
      AppException _ => _unknown,
      Exception _ => _unknown,
      _ => _unknown,
    };
  }
}

/// 皿とカトラリーをモチーフにしたエラー画面用のイラスト。
class _ErrorIllustration extends StatelessWidget {
  const _ErrorIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final plateDiameter = size * 0.73;
    final utensilSize = size * 0.34;
    final plateRadius = plateDiameter / 2;
    const utensilAngle = math.pi / 4;
    final utensilOrbit = plateRadius;
    final utensilOffset = Offset(
      math.cos(utensilAngle) * utensilOrbit,
      math.sin(utensilAngle) * utensilOrbit,
    );

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colors.brandPrimary.withValues(alpha: 0.05),
                  blurRadius: 28,
                  spreadRadius: 6,
                ),
              ],
            ),
            child: SizedBox.square(dimension: size * 0.78),
          ),
          Container(
            width: size * 0.9,
            height: size * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.backgroundTop.withValues(alpha: 0.96),
              boxShadow: [
                BoxShadow(
                  color: colors.backgroundBase.withValues(alpha: 0.9),
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: colors.heading.withValues(alpha: 0.08),
                  blurRadius: 12,
                  spreadRadius: 0.5,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
          Container(
            width: plateDiameter,
            height: plateDiameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colors.errorPlateSurface.withValues(alpha: 0.98),
                  colors.backgroundTop.withValues(alpha: 0.9),
                ],
              ),
              border: Border.all(
                color: colors.surfaceBorder.withValues(alpha: 0.72),
              ),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Transform.translate(
                offset: utensilOffset,
                child: Transform.rotate(
                  angle: -math.pi * 0.2,
                  child: SizedBox(
                    width: utensilSize,
                    height: utensilSize,
                    child: Transform.scale(
                      scaleX: 0.8,
                      scaleY: 1.6,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Icon(
                          Icons.restaurant_rounded,
                          color: colors.accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `ErrorStateView` を widget preview 上で端末風に表示するフレーム。
class _ErrorStatePreviewFrame extends StatelessWidget {
  const _ErrorStatePreviewFrame({
    required this.child,
    required this.deviceSize,
  });

  final Widget child;
  final Size deviceSize;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        backgroundColor: const Color(0xFFE9E2D7),
        body: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 28,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: SizedBox(
                width: deviceSize.width,
                height: deviceSize.height,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildPreview({
  required Exception exception,
}) {
  return _ErrorStatePreviewFrame(
    deviceSize: const Size(375, 667),
    child: ErrorStateView(
      error: exception,
      onPressed: _previewNoop,
    ),
  );
}

@Preview(name: 'Error State Network')
Widget networkErrorStatePreview() {
  return _buildPreview(
    exception: const NetworkException(message: 'network preview'),
  );
}

@Preview(name: 'Error State Auth')
Widget authErrorStatePreview() {
  return _buildPreview(
    exception: const AuthException(message: 'auth preview'),
  );
}

@Preview(name: 'Error State Permission')
Widget permissionErrorStatePreview() {
  return _buildPreview(
    exception: const PermissionException(message: 'permission preview'),
  );
}

@Preview(name: 'Error State Not Found')
Widget notFoundErrorStatePreview() {
  return _buildPreview(
    exception: const NotFoundException(message: 'not found preview'),
  );
}

@Preview(name: 'Error State Validation')
Widget validationErrorStatePreview() {
  return _buildPreview(
    exception: const ValidationException(message: 'validation preview'),
  );
}

@Preview(name: 'Error State Domain')
Widget domainErrorStatePreview() {
  return _buildPreview(
    exception: const DomainException(message: 'domain preview'),
  );
}

@Preview(name: 'Error State Canceled')
Widget canceledErrorStatePreview() {
  return _buildPreview(
    exception: const RequestCanceledException(
      message: 'request canceled preview',
    ),
  );
}

@Preview(name: 'Error State Unknown')
Widget unknownErrorStatePreview() {
  return _buildPreview(
    exception: const UnknownDomainException(message: 'unknown preview'),
  );
}

Future<void> _previewNoop() async {}
