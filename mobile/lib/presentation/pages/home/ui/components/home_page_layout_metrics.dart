part of '../home_page.dart';

class _HomePageLayoutMetrics {
  const _HomePageLayoutMetrics({
    required this.scale,
    required this.contentWidth,
    required this.contentHeight,
    required this.topPadding,
    required this.bottomPadding,
    required this.titleFontSize,
    required this.badgeHorizontalPadding,
    required this.badgeVerticalPadding,
    required this.badgeDotSize,
    required this.badgeSpacing,
    required this.badgeFontSize,
    required this.matchButtonSize,
    required this.matchCanvasSize,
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
    final topPadding = _scaleBetween(4, 28, scale);
    final bottomPadding = _scaleBetween(0, 20, scale);
    const compactContentWidth = 327.0;
    const compactMatchButtonSize = 216.0;
    const matchButtonSideGap =
        (compactContentWidth - compactMatchButtonSize) / 2;
    const maxMatchButtonSize = 280.0;
    final widthExpansionScale = ((contentWidth - 327) / 73).clamp(0.0, 1.0);
    final heightExpansionScale = ((constraints.maxHeight - 667) / 177).clamp(
      0.0,
      1.0,
    );
    final matchScale = math.min(widthExpansionScale, heightExpansionScale);
    final matchCanvasPadding = _lerpBetween(12, 28, matchScale);
    final matchOuterRingScale = _lerpBetween(1.22, 1.3, matchScale);
    final maxButtonSizeByWidth =
        math.max(compactMatchButtonSize, contentWidth - matchCanvasPadding) /
        matchOuterRingScale;
    final targetButtonSizeBySideGap = contentWidth - (matchButtonSideGap * 2);
    final targetButtonSize = _lerpBetween(
      compactMatchButtonSize,
      targetButtonSizeBySideGap,
      heightExpansionScale,
    );
    final matchButtonSize = math
        .min(
          math.min(targetButtonSize, maxButtonSizeByWidth),
          maxMatchButtonSize,
        )
        .clamp(compactMatchButtonSize, maxMatchButtonSize)
        .toDouble();

    return _HomePageLayoutMetrics(
      scale: scale,
      contentWidth: contentWidth,
      contentHeight: math.max(
        0.0,
        constraints.maxHeight - topPadding - bottomPadding,
      ),
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      titleFontSize: _scaleBetween(20, 28, scale),
      badgeHorizontalPadding: _scaleBetween(14, 18, scale),
      badgeVerticalPadding: _scaleBetween(8, 10, scale),
      badgeDotSize: _scaleBetween(7, 8, scale),
      badgeSpacing: _scaleBetween(8, 10, scale),
      badgeFontSize: _scaleBetween(13, 14, scale),
      matchButtonSize: matchButtonSize,
      matchCanvasSize:
          matchButtonSize * matchOuterRingScale + matchCanvasPadding,
      matchHaloScale: _lerpBetween(1.06, 1.125, matchScale),
      matchInnerRingScale: _lerpBetween(1.12, 1.25, matchScale),
      matchOuterRingScale: matchOuterRingScale,
      buddyCardTopPadding: _scaleBetween(14, 20, scale),
      buddyCardHorizontalPadding: _scaleBetween(16, 25, scale),
      buddyCardBottomPadding: _scaleBetween(8, 15, scale),
      buddyTitleFontSize: _scaleBetween(14, 18, scale),
      buddyBodyFontSize: _scaleBetween(11, 14, scale),
      buddyTextSpacing: _scaleBetween(4, 4, scale),
      buddyButtonSpacing: _scaleBetween(8, 24, scale),
      buddyButtonHeight: _scaleBetween(36, 40, scale),
    );
  }

  final double scale;
  final double contentWidth;
  final double contentHeight;
  final double topPadding;
  final double bottomPadding;
  final double titleFontSize;
  final double badgeHorizontalPadding;
  final double badgeVerticalPadding;
  final double badgeDotSize;
  final double badgeSpacing;
  final double badgeFontSize;
  final double matchButtonSize;
  final double matchCanvasSize;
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

  static double _lerpBetween(double min, double max, num t) {
    return min + ((max - min) * t.clamp(0.0, 1.0));
  }
}
