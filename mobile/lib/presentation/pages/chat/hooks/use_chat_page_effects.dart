import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/chat_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/chat_page_state.dart';

const _olderMessagesTriggerOffset = 48.0;
const _autoScrollDuration = Duration(milliseconds: 10);

/// `ChatPage` のスクロールと入力フォーカスに伴う副作用を扱う hook です。
void useChatPageEffects({
  required WidgetRef ref,
  required AsyncValue<ChatPageState> chatState,
  required ChatPageControllerProvider chatProvider,
  required ScrollController scrollController,
  required TextEditingController messageController,
  required FocusNode messageFocusNode,
}) {
  _useLoadOlderMessagesEffect(ref, scrollController, chatProvider);
  _useAutoScrollEffect(chatState, scrollController);
  _useClearBlankMessageOnFocusLoss(messageController, messageFocusNode);
}

void _useLoadOlderMessagesEffect(
  WidgetRef ref,
  ScrollController scrollController,
  ChatPageControllerProvider chatProvider,
) {
  useEffect(() {
    void handleScroll() {
      if (!scrollController.hasClients) {
        return;
      }
      final distanceToOldest =
          scrollController.position.maxScrollExtent -
          scrollController.position.pixels;
      if (distanceToOldest > _olderMessagesTriggerOffset) {
        return;
      }

      unawaited(ref.read(chatProvider.notifier).loadOlderMessages());
    }

    scrollController.addListener(handleScroll);
    return () => scrollController.removeListener(handleScroll);
  }, [scrollController, chatProvider]);
}

void _useAutoScrollEffect(
  AsyncValue<ChatPageState> chatState,
  ScrollController scrollController,
) {
  final data = chatState.asData?.value;
  final messagesLength = data?.messages.length ?? 0;
  final updateSource = data?.messageListUpdateSource;

  useEffect(() {
    if (messagesLength == 0) {
      return null;
    }
    if (updateSource != ChatMessageListUpdateSource.initialLoad &&
        updateSource != ChatMessageListUpdateSource.appended) {
      return null;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatestMessage(scrollController);
    });
    return null;
  }, [messagesLength, updateSource, scrollController]);
}

void _useClearBlankMessageOnFocusLoss(
  TextEditingController messageController,
  FocusNode messageFocusNode,
) {
  useEffect(() {
    void clearBlankMessage() {
      if (messageFocusNode.hasFocus ||
          messageController.text.isEmpty ||
          messageController.text.trim().isNotEmpty) {
        return;
      }

      messageController.clear();
    }

    messageFocusNode.addListener(clearBlankMessage);
    return () => messageFocusNode.removeListener(clearBlankMessage);
  }, [messageController, messageFocusNode]);
}

void _scrollToLatestMessage(ScrollController scrollController) {
  if (!scrollController.hasClients) {
    return;
  }

  unawaited(
    scrollController.animateTo(
      scrollController.position.minScrollExtent,
      duration: _autoScrollDuration,
      curve: Curves.easeOutCubic,
    ),
  );
}
