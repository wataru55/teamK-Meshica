import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// メインタブ配下の共通 Scaffold です。
class MainTabScaffold extends StatelessWidget {
  const MainTabScaffold({
    required this.navigationShell,
    this.showBottomNavigationBar = true,
    this.onProfileTabLongPress,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final bool showBottomNavigationBar;
  final VoidCallback? onProfileTabLongPress;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: showBottomNavigationBar
          ? MainTabNavigationBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (int index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
              onProfileTabLongPress: onProfileTabLongPress,
            )
          : null,
    );
  }
}

/// メインタブの下部ナビゲーションバーです。
class MainTabNavigationBar extends StatelessWidget {
  const MainTabNavigationBar({
    required this.currentIndex,
    required this.onTap,
    this.onProfileTabLongPress,
    super.key,
  });

  static const _historyIndex = 0;
  static const _matchingIndex = 1;
  static const _profileIndex = 2;

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onProfileTabLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labels = [
      context.t.tabs.history,
      context.t.tabs.home,
      context.t.tabs.profile,
    ];

    return Material(
      key: const ValueKey<String>('mainTab.navigationBar'),
      color: colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final metrics = _MainTabNavigationMetrics.fromContext(
            context: context,
            constraints: constraints,
            labels: labels,
          );

          return SafeArea(
            top: false,
            minimum: EdgeInsets.only(bottom: metrics.bottomSpacing),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: metrics.horizontalInset,
              ),
              child: SizedBox(
                height: metrics.height,
                child: Center(
                  child: SizedBox(
                    width: metrics.surfaceWidth,
                    height: metrics.height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: metrics.surfaceTop,
                          left: 0,
                          right: 0,
                          child: _MainTabSurface(
                            metrics: metrics,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MainTabSideButton(
                                    metrics: metrics,
                                    icon: Icons.history_rounded,
                                    label: context.t.tabs.history,
                                    selected: currentIndex == _historyIndex,
                                    onTap: () => onTap(_historyIndex),
                                  ),
                                ),
                                SizedBox(width: metrics.centerSlotWidth),
                                Expanded(
                                  child: _MainTabSideButton(
                                    metrics: metrics,
                                    icon: Icons.person_outline_rounded,
                                    label: context.t.tabs.profile,
                                    selected: currentIndex == _profileIndex,
                                    onTap: () => onTap(_profileIndex),
                                    onLongPress: onProfileTabLongPress,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _MainTabCenterButton(
                          metrics: metrics,
                          label: context.t.tabs.home,
                          selected: currentIndex == _matchingIndex,
                          onTap: () => onTap(_matchingIndex),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MainTabSurface extends StatelessWidget {
  const _MainTabSurface({required this.metrics, required this.child});

  final _MainTabNavigationMetrics metrics;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return DecoratedBox(
      key: const ValueKey<String>('mainTab.surface'),
      decoration: ShapeDecoration(
        color: theme.scaffoldBackgroundColor,
        shape: StadiumBorder(
          side: BorderSide(color: colors.surfaceBorder),
        ),
        shadows: [
          BoxShadow(
            color: colors.shadowSoft,
            blurRadius: metrics.surfaceShadowBlur,
            offset: Offset(0, metrics.surfaceShadowOffsetY),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(height: metrics.surfaceHeight, child: child),
      ),
    );
  }
}

class _MainTabSideButton extends StatelessWidget {
  const _MainTabSideButton({
    required this.metrics,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final _MainTabNavigationMetrics metrics;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final foregroundColor = selected ? colors.brandPrimary : colors.fieldIcon;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        customBorder: const StadiumBorder(),
        splashColor: colors.brandPrimary.withValues(alpha: colors.shadowSoft.a),
        highlightColor: colors.brandPrimary.withValues(
          alpha: colors.shadowSoft.a,
        ),
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: metrics.sideIconSize, color: foregroundColor),
              SizedBox(height: metrics.sideIconLabelGap),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: metrics.sideLabelStyle.copyWith(color: foregroundColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainTabCenterButton extends StatelessWidget {
  const _MainTabCenterButton({
    required this.metrics,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final _MainTabNavigationMetrics metrics;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: SizedBox(
          width: metrics.centerSlotWidth,
          height: metrics.height,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadowSoft,
                      blurRadius: metrics.centerShadowBlur,
                      offset: Offset(0, metrics.centerShadowOffsetY),
                    ),
                  ],
                ),
                child: Material(
                  color: colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    key: const ValueKey<String>('mainTab.matchingButton'),
                    width: metrics.centerButtonSize,
                    height: metrics.centerButtonSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [colors.brandPrimary, colors.matchCtaDeep],
                      ),
                    ),
                    child: InkWell(
                      onTap: onTap,
                      customBorder: const CircleBorder(),
                      splashColor: colors.onBrandPrimary.withValues(
                        alpha: colors.shadowSoft.a,
                      ),
                      highlightColor: colors.onBrandPrimary.withValues(
                        alpha: colors.shadowSoft.a,
                      ),
                      child: Icon(
                        Icons.restaurant_rounded,
                        size: metrics.centerIconSize,
                        color: colors.onBrandPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: metrics.centerLabelTop,
                left: 0,
                right: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: metrics.centerLabelStyle.copyWith(
                      color: colors.heading,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainTabNavigationMetrics {
  const _MainTabNavigationMetrics({
    required this.horizontalInset,
    required this.surfaceWidth,
    required this.height,
    required this.surfaceTop,
    required this.surfaceHeight,
    required this.surfaceShadowBlur,
    required this.surfaceShadowOffsetY,
    required this.centerSlotWidth,
    required this.centerButtonSize,
    required this.centerIconSize,
    required this.centerLabelTop,
    required this.centerShadowBlur,
    required this.centerShadowOffsetY,
    required this.bottomSpacing,
    required this.sideIconSize,
    required this.sideIconLabelGap,
    required this.sideLabelStyle,
    required this.centerLabelStyle,
  });

  factory _MainTabNavigationMetrics.fromContext({
    required BuildContext context,
    required BoxConstraints constraints,
    required List<String> labels,
  }) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final defaultStyle = DefaultTextStyle.of(context).style;
    final labelStyle = theme.textTheme.labelSmall ?? defaultStyle;
    final centerLabelStyle = labelStyle.copyWith(fontWeight: FontWeight.w700);
    final sideLabelStyle = labelStyle.copyWith(fontWeight: FontWeight.w500);
    final labelLineHeight = labels
        .map(
          (label) => _measureText(
            label,
            sideLabelStyle,
            textScaler,
            textDirection,
          ).height,
        )
        .fold<double>(0, math.max);
    final centerLabelHeight = _measureText(
      labels[MainTabNavigationBar._matchingIndex],
      centerLabelStyle,
      textScaler,
      textDirection,
    ).height;
    final themeIconSize = theme.iconTheme.size ?? kMinInteractiveDimension / 2;
    final sideIconLabelGap = labelLineHeight / 3;
    final sideIconSize = math.max(
      labelLineHeight,
      themeIconSize - sideIconLabelGap,
    );
    final centerIconSize = sideIconSize + sideIconLabelGap;
    final verticalPadding = (labelLineHeight + sideIconLabelGap) / 2;
    final surfaceHeight =
        sideIconSize +
        sideIconLabelGap +
        labelLineHeight +
        (verticalPadding * 2);
    final centerButtonSize = math.max(
      kMinInteractiveDimension,
      surfaceHeight - sideIconLabelGap,
    );
    final horizontalInset = labelLineHeight;
    final availableWidth = math.max(
      0,
      constraints.maxWidth - (horizontalInset * 2),
    );
    final surfaceWidth = availableWidth.toDouble();
    final centerSlotWidth = math.max(
      centerButtonSize + (horizontalInset * 2),
      surfaceWidth / 3,
    );
    final surfaceTop = centerButtonSize / 2;
    final centerLabelTop =
        surfaceTop + verticalPadding + sideIconSize + sideIconLabelGap;
    final bottomSpacing = labelLineHeight;
    final height = math.max(
      surfaceTop + surfaceHeight,
      centerLabelTop + centerLabelHeight,
    );

    return _MainTabNavigationMetrics(
      horizontalInset: horizontalInset,
      surfaceWidth: surfaceWidth,
      height: height,
      surfaceTop: surfaceTop,
      surfaceHeight: surfaceHeight,
      surfaceShadowBlur: surfaceHeight / 2,
      surfaceShadowOffsetY: surfaceHeight / 5,
      centerSlotWidth: centerSlotWidth,
      centerButtonSize: centerButtonSize,
      centerIconSize: centerIconSize,
      centerLabelTop: centerLabelTop,
      centerShadowBlur: centerButtonSize / 3,
      centerShadowOffsetY: surfaceTop / 2,
      bottomSpacing: bottomSpacing,
      sideIconSize: sideIconSize,
      sideIconLabelGap: sideIconLabelGap,
      sideLabelStyle: sideLabelStyle,
      centerLabelStyle: centerLabelStyle,
    );
  }

  static Size _measureText(
    String text,
    TextStyle style,
    TextScaler textScaler,
    TextDirection textDirection,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();

    return painter.size;
  }

  final double horizontalInset;
  final double surfaceWidth;
  final double height;
  final double surfaceTop;
  final double surfaceHeight;
  final double surfaceShadowBlur;
  final double surfaceShadowOffsetY;
  final double centerSlotWidth;
  final double centerButtonSize;
  final double centerIconSize;
  final double centerLabelTop;
  final double centerShadowBlur;
  final double centerShadowOffsetY;
  final double bottomSpacing;
  final double sideIconSize;
  final double sideIconLabelGap;
  final TextStyle sideLabelStyle;
  final TextStyle centerLabelStyle;
}
