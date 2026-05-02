import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// Figma の画像アイコンをもとにした共通のプロフィール画像コンポーネント。
///
/// 円形の画像に淡いフレームと影をつけ、一覧やプロフィール導線で
/// 再利用しやすいよう `size` と `imageUrl` のみを公開する。
class ProfileImageIcon extends StatelessWidget {
  const ProfileImageIcon({
    required this.size,
    this.imageUrl,
    this.showShadow = true,
    this.frameColor,
    super.key,
  });

  static const _figmaReferenceSize = 120.0;

  final double size;
  final String? imageUrl;
  final bool showShadow;
  final Color? frameColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final frameWidth = _scaleFromFigma(4);
    final imageInset = _scaleFromFigma(4);
    final loadingIndicatorSize = math.max(18.0, size * 0.28);

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: frameColor ?? colors.backgroundTop,
            width: frameWidth,
          ),
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: _scaleFromFigma(25),
                    offset: Offset(0, _scaleFromFigma(20)),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: _scaleFromFigma(10),
                    offset: Offset(0, _scaleFromFigma(8)),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.all(imageInset),
          child: ClipOval(
            child: _buildImageContent(
              colors: colors,
              loadingIndicatorSize: loadingIndicatorSize,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageContent({
    required AppColorTokens colors,
    required double loadingIndicatorSize,
  }) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _FallbackAvatar(size: size);
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      placeholder: (context, _) => _LoadingAvatar(
        colors: colors,
        size: size,
        loadingIndicatorSize: loadingIndicatorSize,
      ),
      errorWidget: (context, _, _) => _FallbackAvatar(size: size),
    );
  }

  double _scaleFromFigma(double value) {
    return math.max(1.0, size * (value / _figmaReferenceSize));
  }
}

class _LoadingAvatar extends StatelessWidget {
  const _LoadingAvatar({
    required this.colors,
    required this.size,
    required this.loadingIndicatorSize,
  });

  final AppColorTokens colors;
  final double size;
  final double loadingIndicatorSize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: colors.surfaceMuted,
      child: Center(
        child: SizedBox.square(
          dimension: loadingIndicatorSize,
          child: CircularProgressIndicator(
            strokeWidth: math.max(2.0, size * 0.03),
            valueColor: AlwaysStoppedAnimation(colors.brandPrimary),
          ),
        ),
      ),
    );
  }
}

class _FallbackAvatar extends StatelessWidget {
  const _FallbackAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ColoredBox(
      color: colors.surfaceMuted,
      child: Icon(
        Icons.person_rounded,
        size: size * 0.44,
        color: colors.fieldIcon,
      ),
    );
  }
}

// Previews

class _ProfileImageIconPreviewFrame extends StatelessWidget {
  const _ProfileImageIconPreviewFrame({
    required this.child,
    required this.description,
  });

  final Widget child;
  final String description;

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
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    child,
                    const SizedBox(height: 24),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _previewImageUrl =
    'http://localhost:3845/assets/e109cc558de24b372a74046922a1c3d58cca34a9.png';

@Preview(name: 'Profile Image Icon')
Widget profileImageIconPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: _ProfileImageIconPreviewFrame(
      description: t.preview.profileImageIcon.largeDescription,
      child: const ProfileImageIcon(size: 120, imageUrl: _previewImageUrl),
    ),
  );
}

@Preview(name: 'Profile Image Icon Small')
Widget profileImageIconSmallPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: _ProfileImageIconPreviewFrame(
      description: t.preview.profileImageIcon.smallDescription,
      child: const ProfileImageIcon(size: 64, imageUrl: _previewImageUrl),
    ),
  );
}
