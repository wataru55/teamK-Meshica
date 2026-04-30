import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';

/// 参加メンバーのプロフィール画像を横並びで表示するヘッダーです。
class ChatParticipantStrip extends StatelessWidget {
  const ChatParticipantStrip({
    super.key,
    required this.participants,
  });

  static const _baseAvatarSize = 54.0;
  static const _baseSpacing = 8.0;
  static const _minAvatarSize = 32.0;
  static const _minSpacing = 4.0;

  final List<ChatParticipant> participants;

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) {
      return const SizedBox.shrink();
    }

    final participantCount = participants.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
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
              final participant = participants[index];

              return Padding(
                padding: EdgeInsets.only(
                  right: index == participantCount - 1 ? 0 : spacing,
                ),
                child: Semantics(
                  button: true,
                  enabled: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      UserProfileRoute(
                        userId: participant.userId,
                      ).push<void>(context);
                    },
                    child: ProfileImageIcon(
                      size: avatarSize,
                      imageUrl: participant.avatarImageUrl,
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
