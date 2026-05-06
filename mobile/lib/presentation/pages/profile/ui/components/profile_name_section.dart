import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

import '../../extension/profile_ui_ex.dart';

const _collapsedBioMaxLines = 3;
const _expandedBioMaxLines = 6;

class ProfileNameSection extends HookWidget {
  const ProfileNameSection({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          profile.name,
          style: theme.textTheme.headlineLarge?.copyWith(
            color: colors.onBrandPrimary,
            fontSize: 40,
            height: 1.1,
            letterSpacing: -1.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 18),
        _ProfileBioText(
          bio: profile.formattedBio,
          isPlaceholder: !profile.hasBio,
        ),
      ],
    );
  }
}

class _ProfileBioText extends HookWidget {
  const _ProfileBioText({
    required this.bio,
    required this.isPlaceholder,
  });

  final String bio;
  final bool isPlaceholder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isExpanded = useState(false);
    useEffect(() {
      isExpanded.value = false;
      return null;
    }, [bio]);
    final textStyle = theme.textTheme.bodyLarge?.copyWith(
      color: colors.onBrandPrimary.withValues(alpha: 0.94),
      fontSize: 15,
      height: 1.65,
    );
    final actionStyle = theme.textTheme.bodyLarge?.copyWith(
      color: colors.onBrandPrimary,
      fontSize: 13,
      fontWeight: FontWeight.w800,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 384),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCollapsible =
              !isPlaceholder &&
              _exceedsCollapsedLines(
                context: context,
                text: bio,
                style: textStyle,
                maxWidth: constraints.maxWidth,
              );

          return AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ScrollableBioText(
                  bio: bio,
                  isExpanded: isExpanded.value,
                  style: textStyle,
                ),
                if (isCollapsible) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      isExpanded.value = !isExpanded.value;
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: colors.onBrandPrimary,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: actionStyle,
                    ),
                    child: Text(
                      isExpanded.value
                          ? context.t.profile.bioCollapse
                          : context.t.profile.bioExpand,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  bool _exceedsCollapsedLines({
    required BuildContext context,
    required String text,
    required TextStyle? style,
    required double maxWidth,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: _collapsedBioMaxLines,
      textDirection: Directionality.of(context),
    )..layout(maxWidth: maxWidth);

    return textPainter.didExceedMaxLines;
  }
}

class _ScrollableBioText extends StatelessWidget {
  const _ScrollableBioText({
    required this.bio,
    required this.isExpanded,
    required this.style,
  });

  final String bio;
  final bool isExpanded;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (!isExpanded) {
      return Text(
        bio,
        style: style,
        maxLines: _collapsedBioMaxLines,
        overflow: TextOverflow.ellipsis,
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: _expandedBioMaxHeight),
      child: SingleChildScrollView(
        child: Text(bio, style: style),
      ),
    );
  }

  double get _expandedBioMaxHeight {
    return _lineHeight * _expandedBioMaxLines;
  }

  double get _lineHeight {
    final fontSize = style?.fontSize ?? 15;
    final height = style?.height ?? 1;
    return fontSize * height;
  }
}

extension on Profile {
  bool get hasBio {
    final resolvedBio = bio?.trim();
    return resolvedBio != null && resolvedBio.isNotEmpty;
  }
}
