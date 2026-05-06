part of '../home_page.dart';

/// ホーム画面の中心にある、マスコットと円形ボタンをまとめたマッチ開始CTAです。
class _MatchingStartCta extends HookWidget {
  const _MatchingStartCta({required this.metrics, this.onTap});

  static const _rippleDuration = Duration(milliseconds: 2600);
  static const _speechCycleDuration = Duration(seconds: 10);
  static const _speechVisibleProgress = 0.3;
  static const _mascotOffsetFactor = 0.63;
  static const _mascotSizeFactor = 0.65;

  final _HomePageLayoutMetrics metrics;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final rippleController = useAnimationController(duration: _rippleDuration);
    final speechController = useAnimationController(
      duration: _speechCycleDuration,
    );
    final speechMessages = context.t.home.matchStart.speeches;
    final speechMessagesKey = speechMessages.join('\n');
    final random = useMemoized(math.Random.new, const []);
    final initialSpeechMessage = useMemoized(
      () => _pickSpeechMessage(speechMessages, random),
      [speechMessagesKey, random],
    );
    final speechMessage = useState(initialSpeechMessage);
    final previousSpeechProgress = useRef<double>(speechController.value);
    final ctaAnimation = useMemoized<Listenable>(
      () => Listenable.merge([rippleController, speechController]),
      [rippleController, speechController],
    );

    useEffect(() {
      rippleController.repeat();
      speechController.repeat();
      return null;
    }, [rippleController, speechController]);

    useEffect(() {
      if (!speechMessages.contains(speechMessage.value)) {
        speechMessage.value = initialSpeechMessage;
      }
      return null;
    }, [speechMessagesKey, initialSpeechMessage]);

    useEffect(() {
      void updateSpeechMessage() {
        final currentProgress = speechController.value;
        if (currentProgress < previousSpeechProgress.value) {
          speechMessage.value = _pickSpeechMessage(
            speechMessages,
            random,
            previousMessage: speechMessage.value,
          );
        }
        previousSpeechProgress.value = currentProgress;
      }

      speechController.addListener(updateSpeechMessage);
      return () => speechController.removeListener(updateSpeechMessage);
    }, [speechController, speechMessagesKey, random]);

    final buttonSize = metrics.matchButtonSize;
    final haloSize = buttonSize * metrics.matchHaloScale;
    final innerRingSize = buttonSize * metrics.matchInnerRingScale;
    final outerRingSize = buttonSize * metrics.matchOuterRingScale;
    final iconSize = buttonSize * 0.22;
    final mascotSize = buttonSize * _mascotSizeFactor;
    final mascotTopOverflow =
        (buttonSize * _mascotOffsetFactor) +
        (mascotSize / 2) -
        (buttonSize / 2);
    final canvasOverflow = math.max(
      0.0,
      (metrics.matchCanvasSize - buttonSize) / 2,
    );
    final topInset = math.max(mascotTopOverflow, canvasOverflow);
    final bottomInset = canvasOverflow;

    return Center(
      child: SizedBox(
        key: const ValueKey<String>('home.matchStart.cta'),
        width: metrics.matchCanvasSize,
        height: topInset + buttonSize + bottomInset,
        child: Padding(
          padding: EdgeInsets.only(top: topInset, bottom: bottomInset),
          child: Center(
            child: SizedBox(
              key: const ValueKey<String>('home.matchStart.canvas'),
              width: buttonSize,
              height: buttonSize,
              child: OverflowBox(
                minWidth: metrics.matchCanvasSize,
                maxWidth: metrics.matchCanvasSize,
                minHeight: metrics.matchCanvasSize,
                maxHeight: metrics.matchCanvasSize,
                child: AnimatedBuilder(
                  animation: ctaAnimation,
                  child: _MatchingStartCtaFace(
                    size: buttonSize,
                    iconSize: iconSize,
                    colors: colors,
                    theme: theme,
                    onTap: onTap,
                  ),
                  builder: (context, child) {
                    final progress = rippleController.value;
                    final breathe = (math.sin(progress * math.pi * 2) + 1) / 2;
                    final isSpeechBubbleVisible =
                        speechController.value < _speechVisibleProgress;

                    return Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        _MatchingStartCtaEffects(
                          progress: progress,
                          breathe: breathe,
                          haloSize: haloSize,
                          innerRingSize: innerRingSize,
                          outerRingSize: outerRingSize,
                          colors: colors,
                        ),
                        Transform.translate(
                          offset: Offset(0, -buttonSize * _mascotOffsetFactor),
                          child: _MatchingStartCtaMascot(
                            size: mascotSize,
                            isTalking: isSpeechBubbleVisible,
                          ),
                        ),
                        if (isSpeechBubbleVisible)
                          Positioned(
                            key: const ValueKey<String>(
                              'home.matchStart.speechBubble',
                            ),
                            left: buttonSize * 0.80,
                            bottom: buttonSize * 1.40,
                            child: _MatchingStartSpeechBubble(
                              message: speechMessage.value,
                              maxWidth: buttonSize * 0.62,
                            ),
                          ),
                        Transform.scale(
                          scale: 1 + (breathe * 0.012),
                          child: child,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _pickSpeechMessage(
    List<String> speechMessages,
    math.Random random, {
    String? previousMessage,
  }) {
    if (speechMessages.isEmpty) {
      return '';
    }
    if (speechMessages.length == 1) {
      return speechMessages.single;
    }

    final nextCandidates = [
      for (final message in speechMessages)
        if (message != previousMessage) message,
    ];
    final candidates = nextCandidates.isEmpty ? speechMessages : nextCandidates;
    return candidates[random.nextInt(candidates.length)];
  }
}
