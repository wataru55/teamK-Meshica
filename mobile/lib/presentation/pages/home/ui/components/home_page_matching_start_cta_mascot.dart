part of '../home_page.dart';

/// CTAの後ろから覗くマスコットのRiveアニメーションです。
class _MatchingStartCtaMascot extends HookWidget {
  const _MatchingStartCtaMascot({
    required this.size,
    required this.isTalking,
  });

  static const _assetPath = 'assets/animations/meshica.riv';
  static const _stateMachineName = 'Meshica';
  static const _isTalkingInputName = 'isTalking';

  final double size;
  final bool isTalking;

  @override
  Widget build(BuildContext context) {
    if (_isFlutterTest) {
      return SizedBox.square(
        key: const ValueKey<String>('home.matchStart.meshicaPeek'),
        dimension: size,
      );
    }

    final fileLoader = useMemoized<rive.FileLoader>(
      () => rive.FileLoader.fromAsset(
        _assetPath,
        riveFactory: rive.Factory.rive,
      ),
      const [],
    );

    useEffect(() {
      return fileLoader.dispose;
    }, [fileLoader]);

    final riveController = useState<rive.RiveWidgetController?>(null);

    useEffect(() {
      _syncIsTalkingInput(riveController.value, isTalking);
      return null;
    }, [riveController.value, isTalking]);

    return SizedBox.square(
      key: const ValueKey<String>('home.matchStart.meshicaPeek'),
      dimension: size,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: rive.RiveWidgetBuilder(
            fileLoader: fileLoader,
            stateMachineSelector: rive.StateMachineSelector.byName(
              _stateMachineName,
            ),
            onLoaded: (state) {
              riveController.value = state.controller;
              _syncIsTalkingInput(state.controller, isTalking);
            },
            builder: (context, state) {
              return switch (state) {
                rive.RiveLoaded() => rive.RiveWidget(
                  controller: state.controller,
                  fit: rive.Fit.contain,
                  alignment: Alignment.bottomCenter,
                ),
                rive.RiveLoading() || rive.RiveFailed() => const SizedBox(),
              };
            },
          ),
        ),
      ),
    );
  }

  static bool get _isFlutterTest {
    return Platform.environment.containsKey('FLUTTER_TEST') ||
        Platform.resolvedExecutable.contains('flutter_tester');
  }

  static void _syncIsTalkingInput(
    rive.RiveWidgetController? controller,
    bool isTalking,
  ) {
    // Rive 側で用意した state machine input を直接切り替える。
    // ignore: deprecated_member_use
    controller?.stateMachine.boolean(_isTalkingInputName)?.value = isTalking;
  }
}
