import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

/// 画面全体を暗く覆い、中央にローディングを重ねる共通 overlay。
///
/// 各画面の `body` や主要コンテンツを `child` として包むだけで、
/// 入力をブロックしながらローディング状態を表現できる。
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    required this.child,
    required this.isLoading,
    this.alignment = Alignment.center,
    super.key,
  });

  static const _transitionDuration = Duration(milliseconds: 180);

  final Widget child;
  final bool isLoading;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: false,
              child: AnimatedOpacity(
                opacity: 1,
                duration: _transitionDuration,
                curve: Curves.easeOutCubic,
                child: _LoadingOverlayLayer(alignment: alignment),
              ),
            ),
          ),
      ],
    );
  }
}

class _LoadingOverlayLayer extends StatelessWidget {
  const _LoadingOverlayLayer({required this.alignment});

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Stack(
      fit: StackFit.expand,
      children: [
        ModalBarrier(
          dismissible: false,
          color: colors.heading.withValues(alpha: 0.56),
        ),
        Align(
          alignment: alignment,
          child: Semantics(
            container: true,
            liveRegion: true,
            child: const _LoadingOverlayIndicator(),
          ),
        ),
      ],
    );
  }
}

class _LoadingOverlayIndicator extends StatelessWidget {
  const _LoadingOverlayIndicator();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundTop.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: colors.onBrandPrimary.withValues(alpha: 0.14),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox.square(
          dimension: 32,
          child: CircularProgressIndicator(
            strokeWidth: 4,
            strokeCap: StrokeCap.round,
            valueColor: AlwaysStoppedAnimation(
              colors.onBrandPrimary.withValues(alpha: 0.96),
            ),
            backgroundColor: colors.onBrandPrimary.withValues(alpha: 0.24),
          ),
        ),
      ),
    );
  }
}

// Previews

class _LoadingOverlayPreviewFrame extends StatelessWidget {
  const _LoadingOverlayPreviewFrame({required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: LoadingOverlay(
          isLoading: isLoading,
          child: const _LoadingOverlayPreviewBody(),
        ),
      ),
    );
  }
}

class _LoadingOverlayPreviewBody extends StatelessWidget {
  const _LoadingOverlayPreviewBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final headline =
        Theme.of(context).textTheme.headlineLarge ??
        const TextStyle(fontSize: 36, fontWeight: FontWeight.w900);

    return DecoratedBox(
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t.preview.loadingOverlay.headline,
                    style: headline,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.preview.loadingOverlay.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  PrimaryButton(
                    label: t.home.matchStart.label,
                    onPressed: _previewNoop,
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

@Preview(name: 'Loading Overlay')
Widget loadingOverlayPreview() {
  return const _LoadingOverlayPreviewFrame(isLoading: true);
}

@Preview(name: 'Loading Overlay Hidden')
Widget loadingOverlayHiddenPreview() {
  return const _LoadingOverlayPreviewFrame(isLoading: false);
}

void _previewNoop() {}
