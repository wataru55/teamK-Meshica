import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_controller.dart';

/// 認証済み main shell 配下でメッセージイベント購読を維持する lifecycle widget です。
class MessageEventsLifecycle extends HookConsumerWidget {
  const MessageEventsLifecycle({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(
      messageEventsControllerProvider.select(
        (state) => state.status,
      ),
    );

    useOnAppLifecycleStateChange((_, current) {
      if (current != AppLifecycleState.resumed) {
        return;
      }

      ref
          .read(messageEventsControllerProvider.notifier)
          .ensureSubscriptionOnAppResume();
    });

    return child;
  }
}
