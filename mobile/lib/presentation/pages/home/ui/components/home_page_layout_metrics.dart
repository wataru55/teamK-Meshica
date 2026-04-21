part of '../home_page.dart';

class _HomePageLayoutMetrics {
  const _HomePageLayoutMetrics({
    required this.scale,
    required this.contentWidth,
    required this.contentHeight,
    required this.topPadding,
    required this.bottomPadding,
    required this.heroToCtaSpacing,
    required this.ctaToCardSpacing,
    required this.titleFontSize,
    required this.badgeHorizontalPadding,
    required this.badgeVerticalPadding,
    required this.badgeDotSize,
    required this.badgeSpacing,
    required this.badgeFontSize,
    required this.matchButtonMinSize,
    required this.matchButtonMaxSize,
    required this.matchCanvasPadding,
    required this.matchHaloScale,
    required this.matchInnerRingScale,
    required this.matchOuterRingScale,
    required this.buddyCardTopPadding,
    required this.buddyCardHorizontalPadding,
    required this.buddyCardBottomPadding,
    required this.buddyTitleFontSize,
    required this.buddyBodyFontSize,
    required this.buddyTextSpacing,
    required this.buddyButtonSpacing,
    required this.buddyButtonHeight,
  });

  factory _HomePageLayoutMetrics.fromConstraints(
    BoxConstraints constraints, {
    required double horizontalPadding,
    required double maxContentWidth,
  }) {
    const referenceContentWidth = 400.0;
    const referenceContentHeight = 760.0;
    final availableWidth = math.max(
      0.0,
      constraints.maxWidth - (horizontalPadding * 2),
    );
    final contentWidth = math.min(availableWidth, maxContentWidth);
    final widthScale = (contentWidth / referenceContentWidth)
        .clamp(0.72, 1.0)
        .toDouble();
    final heightScale = (constraints.maxHeight / referenceContentHeight)
        .clamp(0.72, 1.0)
        .toDouble();
    final scale = math.min(widthScale, heightScale).toDouble();
    final topPadding = _scaleBetween(28, 48, scale);
    final bottomPadding = _scaleBetween(24, 40, scale);

    return _HomePageLayoutMetrics(
      scale: scale,
      contentWidth: contentWidth,
      contentHeight: math.max(
        0.0,
        constraints.maxHeight - topPadding - bottomPadding,
      ),
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      heroToCtaSpacing: _scaleBetween(20, 44, scale),
      ctaToCardSpacing: _scaleBetween(14, 48, scale),
      titleFontSize: _scaleBetween(20, 28, scale),
      badgeHorizontalPadding: _scaleBetween(14, 18, scale),
      badgeVerticalPadding: _scaleBetween(8, 10, scale),
      badgeDotSize: _scaleBetween(7, 8, scale),
      badgeSpacing: _scaleBetween(8, 10, scale),
      badgeFontSize: _scaleBetween(13, 14, scale),
      matchButtonMinSize: _scaleBetween(164, 216, scale),
      matchButtonMaxSize: _scaleBetween(228, 272, scale),
      matchCanvasPadding: _scaleBetween(18, 40, scale),
      matchHaloScale: _scaleBetween(1.08, 1.125, scale),
      matchInnerRingScale: _scaleBetween(1.18, 1.25, scale),
      matchOuterRingScale: _scaleBetween(1.28, 1.375, scale),
      buddyCardTopPadding: _scaleBetween(18, 40, scale),
      buddyCardHorizontalPadding: _scaleBetween(18, 25, scale),
      buddyCardBottomPadding: _scaleBetween(18, 24, scale),
      buddyTitleFontSize: _scaleBetween(15, 18, scale),
      buddyBodyFontSize: _scaleBetween(12, 14, scale),
      buddyTextSpacing: _scaleBetween(6, 10, scale),
      buddyButtonSpacing: _scaleBetween(14, 24, scale),
      buddyButtonHeight: _scaleBetween(48, 64, scale),
    );
  }

  final double scale;
  final double contentWidth;
  final double contentHeight;
  final double topPadding;
  final double bottomPadding;
  final double heroToCtaSpacing;
  final double ctaToCardSpacing;
  final double titleFontSize;
  final double badgeHorizontalPadding;
  final double badgeVerticalPadding;
  final double badgeDotSize;
  final double badgeSpacing;
  final double badgeFontSize;
  final double matchButtonMinSize;
  final double matchButtonMaxSize;
  final double matchCanvasPadding;
  final double matchHaloScale;
  final double matchInnerRingScale;
  final double matchOuterRingScale;
  final double buddyCardTopPadding;
  final double buddyCardHorizontalPadding;
  final double buddyCardBottomPadding;
  final double buddyTitleFontSize;
  final double buddyBodyFontSize;
  final double buddyTextSpacing;
  final double buddyButtonSpacing;
  final double buddyButtonHeight;

  static double _scaleBetween(double min, double max, double scale) {
    return min + ((max - min) * ((scale - 0.72) / 0.28).clamp(0.0, 1.0));
  }
}
