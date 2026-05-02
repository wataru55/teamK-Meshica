import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';

/// 参加メンバーのプロフィール画像を AppBar 上で表示するアクションです。
///
/// 複数人いる場合は閉じた状態で画像を重ね、タップすると横並びへ展開します。
class ChatParticipantStrip extends HookWidget {
  const ChatParticipantStrip({
    super.key,
    required this.participants,
    required this.currentUserId,
  });

  static const _baseAvatarSize = 48.0;
  static const _baseExpandedSpacing = 8.0;
  static const _minAvatarSize = 24.0;
  static const _minExpandedSpacing = 3.0;
  static const _horizontalPadding = 8.0;
  static const _collapsedStepRatio = 0.54;
  static const _animationDuration = Duration(milliseconds: 260);
  static const _animationCurve = Curves.easeOutCubic;

  final List<ChatParticipant> participants;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final visibleParticipants = participants
        .where((participant) => participant.userId != currentUserId)
        .toList(growable: false);

    if (visibleParticipants.isEmpty) {
      return const SizedBox.shrink();
    }

    final isExpanded = useState(false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = _resolveMaxWidth(context, constraints);
        final metrics = _ChatParticipantStripMetrics.resolve(
          participantCount: visibleParticipants.length,
          maxWidth: maxWidth,
        );

        if (visibleParticipants.length == 1) {
          return SizedBox(
            width: metrics.collapsedWidth,
            height: kToolbarHeight,
            child: Center(
              child: _ChatParticipantAvatarButton(
                participant: visibleParticipants.single,
                size: metrics.avatarSize,
              ),
            ),
          );
        }

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: isExpanded.value ? 1 : 0),
          duration: _animationDuration,
          curve: _animationCurve,
          builder: (context, progress, _) {
            final width = ui.lerpDouble(
              metrics.collapsedWidth,
              metrics.expandedWidth,
              progress,
            )!;

            return SizedBox(
              width: width,
              height: kToolbarHeight,
              child: _AnimatedParticipantStack(
                participants: visibleParticipants,
                width: width,
                avatarSize: metrics.avatarSize,
                collapsedStep: metrics.collapsedStep,
                expandedSpacing: metrics.expandedSpacing,
                progress: progress,
                onExpand: () {
                  isExpanded.value = true;
                },
              ),
            );
          },
        );
      },
    );
  }

  double _resolveMaxWidth(
    BuildContext context,
    BoxConstraints constraints,
  ) {
    if (constraints.hasBoundedWidth && constraints.maxWidth.isFinite) {
      return math.max(_baseAvatarSize, constraints.maxWidth);
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    return math.max(_baseAvatarSize, screenWidth - kToolbarHeight - 24);
  }
}

class _AnimatedParticipantStack extends StatelessWidget {
  const _AnimatedParticipantStack({
    required this.participants,
    required this.width,
    required this.avatarSize,
    required this.collapsedStep,
    required this.expandedSpacing,
    required this.progress,
    required this.onExpand,
  });

  final List<ChatParticipant> participants;
  final double width;
  final double avatarSize;
  final double collapsedStep;
  final double expandedSpacing;
  final double progress;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final participantCount = participants.length;
    final collapsedContentWidth =
        avatarSize + (collapsedStep * (participantCount - 1));
    final expandedContentWidth =
        (avatarSize * participantCount) +
        (expandedSpacing * (participantCount - 1));
    final top = (kToolbarHeight - avatarSize) / 2;
    final stack = ClipRect(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (
            var paintIndex = participantCount - 1;
            paintIndex >= 0;
            paintIndex--
          )
            _AnimatedParticipantAvatar(
              participant: participants[paintIndex],
              left: ui.lerpDouble(
                width -
                    ChatParticipantStrip._horizontalPadding -
                    collapsedContentWidth +
                    (collapsedStep * paintIndex),
                width -
                    ChatParticipantStrip._horizontalPadding -
                    expandedContentWidth +
                    ((avatarSize + expandedSpacing) * paintIndex),
                progress,
              )!,
              top: top,
              size: avatarSize,
              isExpanded: progress > 0.98,
            ),
        ],
      ),
    );

    if (progress > 0.98) {
      return stack;
    }

    return Semantics(
      button: true,
      enabled: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onExpand,
        child: stack,
      ),
    );
  }
}

class _AnimatedParticipantAvatar extends StatelessWidget {
  const _AnimatedParticipantAvatar({
    required this.participant,
    required this.left,
    required this.top,
    required this.size,
    required this.isExpanded,
  });

  final ChatParticipant participant;
  final double left;
  final double top;
  final double size;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Positioned(
      left: left,
      top: top,
      child: isExpanded
          ? _ChatParticipantAvatarButton(
              participant: participant,
              size: size,
            )
          : ProfileImageIcon(
              size: size,
              imageUrl: participant.avatarImageUrl,
              showShadow: false,
              frameColor: colors.errorPlateSurface,
            ),
    );
  }
}

class _ChatParticipantAvatarButton extends StatelessWidget {
  const _ChatParticipantAvatarButton({
    required this.participant,
    required this.size,
  });

  final ChatParticipant participant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      enabled: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          UserProfileRoute(userId: participant.userId).push<void>(context);
        },
        child: ProfileImageIcon(
          size: size,
          imageUrl: participant.avatarImageUrl,
          showShadow: false,
          frameColor: colors.errorPlateSurface,
        ),
      ),
    );
  }
}

@immutable
class _ChatParticipantStripMetrics {
  const _ChatParticipantStripMetrics({
    required this.avatarSize,
    required this.expandedSpacing,
    required this.collapsedStep,
    required this.collapsedWidth,
    required this.expandedWidth,
  });

  final double avatarSize;
  final double expandedSpacing;
  final double collapsedStep;
  final double collapsedWidth;
  final double expandedWidth;

  static _ChatParticipantStripMetrics resolve({
    required int participantCount,
    required double maxWidth,
  }) {
    final maxContentWidth = math.max(
      ChatParticipantStrip._baseAvatarSize,
      maxWidth - (ChatParticipantStrip._horizontalPadding * 2),
    );
    final baseExpandedContentWidth =
        (ChatParticipantStrip._baseAvatarSize * participantCount) +
        (ChatParticipantStrip._baseExpandedSpacing * (participantCount - 1));
    final baseScale = math.min(1.0, maxContentWidth / baseExpandedContentWidth);
    var avatarSize = math.max(
      ChatParticipantStrip._minAvatarSize,
      ChatParticipantStrip._baseAvatarSize * baseScale,
    );
    var expandedSpacing = math.max(
      ChatParticipantStrip._minExpandedSpacing,
      ChatParticipantStrip._baseExpandedSpacing * baseScale,
    );
    var expandedContentWidth =
        (avatarSize * participantCount) +
        (expandedSpacing * (participantCount - 1));

    if (expandedContentWidth > maxContentWidth && participantCount > 0) {
      expandedSpacing = ChatParticipantStrip._minExpandedSpacing;
      avatarSize = math.max(
        18,
        (maxContentWidth - (expandedSpacing * (participantCount - 1))) /
            participantCount,
      );
      expandedContentWidth =
          (avatarSize * participantCount) +
          (expandedSpacing * (participantCount - 1));
    }

    final collapsedStep = avatarSize * ChatParticipantStrip._collapsedStepRatio;
    final collapsedContentWidth =
        avatarSize + (collapsedStep * (participantCount - 1));
    final collapsedWidth = math.min(
      maxWidth,
      collapsedContentWidth + (ChatParticipantStrip._horizontalPadding * 2),
    );
    final expandedWidth = math.min(
      maxWidth,
      expandedContentWidth + (ChatParticipantStrip._horizontalPadding * 2),
    );

    return _ChatParticipantStripMetrics(
      avatarSize: avatarSize,
      expandedSpacing: expandedSpacing,
      collapsedStep: collapsedStep,
      collapsedWidth: collapsedWidth,
      expandedWidth: expandedWidth,
    );
  }
}
