import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';

/// 参加メンバーのプロフィール画像を横並びで表示するヘッダーです。
class ChatParticipantStrip extends StatelessWidget {
  const ChatParticipantStrip({
    super.key,
    required this.imageUrl,
    required this.participantUserIds,
  });

  static const _baseAvatarSize = 64.0;
  static const _baseSpacing = 8.0;
  static const _minAvatarSize = 40.0;
  static const _minSpacing = 4.0;

  final String imageUrl;
  final List<String> participantUserIds;

  @override
  Widget build(BuildContext context) {
    if (participantUserIds.isEmpty) {
      return const SizedBox.shrink();
    }

    final participantCount = participantUserIds.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 15, 18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final referenceWidth =
              (_baseAvatarSize * participantCount) +
              (_baseSpacing * (participantCount - 1));
          final scale = (constraints.maxWidth / referenceWidth).clamp(0.0, 1.0);
          final avatarSize = (_baseAvatarSize * scale).clamp(
            _minAvatarSize,
            _baseAvatarSize,
          );
          final spacing = (_baseSpacing * scale).clamp(
            _minSpacing,
            _baseSpacing,
          );

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(participantCount, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: index == participantCount - 1 ? 0 : spacing,
                ),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    UserProfileRoute(
                      userId: participantUserIds[index],
                    ).push<void>(context);
                  },
                  child: ProfileImageIcon(size: avatarSize, imageUrl: imageUrl),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
