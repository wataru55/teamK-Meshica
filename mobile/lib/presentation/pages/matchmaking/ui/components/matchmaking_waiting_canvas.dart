part of '../matchmaking_page.dart';

/// 待機画面全体の固定レイアウトを、Figma 座標ベースで組み立てるキャンバスです。
class _WaitingCanvas extends HookWidget {
  const _WaitingCanvas({
    required this.state,
    required this.onCancel,
    required this.onOpenChat,
  });

  static const referenceWidth = 342.0;
  static const _referenceHeight = 720.0;
  static const _matchTransitionDuration = Duration(milliseconds: 2200);
  static const _defaultMatchSlotSize = 88.0;
  static const maxMatchedMemberCount = 5;
  static const _currentUserAvatarLeft = 122.0;
  static const _currentUserAvatarTop = 386.0;
  static const _currentUserAvatarSize = 96.0;
  static const _matchSlotOrbitRadius = 128.0;
  static const _matchedSlots = <_MatchProfileSlotSpec>[
    _MatchProfileSlotSpec(
      vertexIndex: 0,
      fillStart: 0.08,
      fillEnd: 0.30,
    ),
    _MatchProfileSlotSpec(
      vertexIndex: 1,
      fillStart: 0.24,
      fillEnd: 0.46,
    ),
    _MatchProfileSlotSpec(
      vertexIndex: 4,
      fillStart: 0.24,
      fillEnd: 0.46,
    ),
    _MatchProfileSlotSpec(
      vertexIndex: 2,
      fillStart: 0.40,
      fillEnd: 0.62,
    ),
    _MatchProfileSlotSpec(
      vertexIndex: 3,
      fillStart: 0.40,
      fillEnd: 0.62,
    ),
  ];

  static const Offset _currentUserAvatarCenter = Offset(
    _currentUserAvatarLeft + (_currentUserAvatarSize / 2),
    _currentUserAvatarTop + (_currentUserAvatarSize / 2),
  );

  final MatchmakingPageState state;
  final VoidCallback onCancel;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    assert(_matchedSlots.length == maxMatchedMemberCount);

    final controller = useAnimationController(
      duration: _matchTransitionDuration,
      initialValue: state.phase == MatchmakingPhase.matched ? 1 : 0,
    );
    final animatedProgress = useAnimation(controller);
    final participantLayout = state.participantLayout;
    final surroundingParticipants = participantLayout.surroundingParticipants;
    final centerParticipant = participantLayout.centerParticipant;
    final hasResolvedCurrentUser = switch (state.phase) {
      MatchmakingPhase.matched => centerParticipant != null,
      _ => state.currentUserId != null,
    };
    final centerAvatarImageUrl = state.phase == MatchmakingPhase.matched
        ? centerParticipant?.avatarImageUrl
        : state.currentUserAvatarUrl;

    useEffect(() {
      if (state.phase == MatchmakingPhase.matched) {
        controller.forward(from: 0);
      } else {
        controller.value = 0;
      }

      return null;
    }, [controller, state.phase]);

    final progress = state.phase == MatchmakingPhase.matched
        ? animatedProgress
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final widthScale = constraints.maxWidth / referenceWidth;
        final heightScale = constraints.maxHeight / _referenceHeight;
        final scale = math.min(widthScale, heightScale);
        final width = referenceWidth * scale;

        return SizedBox(
          width: width,
          height: _referenceHeight * scale,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 123 * scale,
                top: 0,
                child: _WaitingHeroIcon(scale: scale),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 101 * scale,
                child: _MatchStatusHeadline(
                  scale: scale,
                  matchProgress: progress,
                ),
              ),
              Positioned(
                left: -24 * scale,
                right: -24 * scale,
                top: 160 * scale,
                child: _MatchStatusMessage(
                  scale: scale,
                  matchProgress: progress,
                ),
              ),
              Positioned(
                left: 32 * scale,
                top: 290 * scale,
                child: _MatchedOrbit(
                  scale: scale,
                  progress: _MatchmakingMotion.intervalProgress(
                    progress,
                    0.22,
                    0.62,
                  ),
                ),
              ),
              for (final entry in _matchedSlots.asMap().entries)
                Builder(
                  builder: (context) {
                    final slotIndex = entry.key;
                    final slot = entry.value;
                    final participant =
                        slotIndex < surroundingParticipants.length
                        ? surroundingParticipants[slotIndex]
                        : null;
                    final slotTopLeft = _matchSlotTopLeftForVertex(
                      slot.vertexIndex,
                      _WaitingCanvas._defaultMatchSlotSize,
                    );
                    final fillProgress =
                        state.phase == MatchmakingPhase.matched &&
                            participant != null
                        ? Curves.easeOutBack
                              .transform(
                                _MatchmakingMotion.intervalProgress(
                                  progress,
                                  slot.fillStart,
                                  slot.fillEnd,
                                ),
                              )
                              .clamp(0.0, 1.0)
                        : 0.0;

                    return Positioned(
                      left: slotTopLeft.dx * scale,
                      top: slotTopLeft.dy * scale,
                      child: _AnimatedMatchProfileSlot(
                        size: _WaitingCanvas._defaultMatchSlotSize * scale,
                        fillProgress: fillProgress,
                        hasParticipant: participant != null,
                        imageUrl: participant?.avatarImageUrl,
                      ),
                    );
                  },
                ),
              Positioned(
                left: _currentUserAvatarLeft * scale,
                top: _currentUserAvatarTop * scale,
                child: _CurrentUserAvatar(
                  scale: scale,
                  matchProgress: progress,
                  hasResolvedUser: hasResolvedCurrentUser,
                  imageUrl: centerAvatarImageUrl,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 648 * scale,
                child: _MatchActionArea(
                  scale: scale,
                  phase: state.phase,
                  matchProgress: progress,
                  isCancelling: state.isCancelling,
                  onCancel: onCancel,
                  onOpenChat: onOpenChat,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Offset _matchSlotTopLeftForVertex(int vertexIndex, double slotSize) {
    final angle = (-math.pi / 2) + ((2 * math.pi / 5) * vertexIndex);
    final slotCenter = Offset(
      _currentUserAvatarCenter.dx + (_matchSlotOrbitRadius * math.cos(angle)),
      _currentUserAvatarCenter.dy + (_matchSlotOrbitRadius * math.sin(angle)),
    );

    return slotCenter - Offset(slotSize / 2, slotSize / 2);
  }
}

abstract final class _MatchmakingMotion {
  static double intervalProgress(double value, double start, double end) {
    final normalized = ((value - start) / (end - start)).clamp(0.0, 1.0);
    return Curves.easeInOutCubic.transform(normalized);
  }
}
