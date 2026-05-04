import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/normalization/string_ex.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/extension/widget_ref_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/hooks/use_chat_page_effects.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/chat_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/open_external_url_action.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/request_destination_recommendation_action.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/request_topic_recommendation_action.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_bottom_area.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_list.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_participant_strip.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// グループチャット画面全体のレイアウトを構成するページです。
class ChatPage extends HookConsumerWidget {
  const ChatPage({super.key, this.groupId, this.participantUserIds});

  final String? groupId;
  final List<String>? participantUserIds;

  static void _handleAddPressed() {}

  static void _clearChatBodyFocus() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolvedPartyId = groupId.trimmedNonEmptyOrNull;
    if (resolvedPartyId == null) {
      return PlaceholderPageScaffold(
        title: context.t.chat.missingParty.title,
        description: context.t.chat.missingParty.description,
      );
    }

    final currentUserId = ref
        .watch(currentUserIdProvider)
        .trimmedNonEmptyOrNull;
    if (currentUserId == null) {
      return PlaceholderPageScaffold(
        title: context.t.chat.missingCurrentUser.title,
        description: context.t.chat.missingCurrentUser.description,
      );
    }

    final chatProvider = chatPageControllerProvider(
      partyId: resolvedPartyId,
      currentUserId: currentUserId,
    );
    final chatState = ref.watch(chatProvider);
    final requestDestinationRecommendationAction = ref.watch(
      requestDestinationRecommendationActionProvider,
    );
    final requestTopicRecommendationAction = ref.watch(
      requestTopicRecommendationActionProvider,
    );
    final isRequestingDestinationRecommendation =
        requestDestinationRecommendationAction is AsyncLoading<void>;
    final isRequestingTopicRecommendation =
        requestTopicRecommendationAction is AsyncLoading<void>;
    ref.handleAsyncValue<void>(
      context,
      requestDestinationRecommendationActionProvider,
    );
    ref.handleAsyncValue<void>(
      context,
      requestTopicRecommendationActionProvider,
    );
    ref.handleAsyncValue<void>(context, openExternalUrlActionProvider);
    final messageController = useTextEditingController();
    final messageFocusNode = useFocusNode();
    final scrollController = useScrollController();
    useListenable(messageController);
    useListenable(messageFocusNode);
    useChatPageEffects(
      ref: ref,
      chatState: chatState,
      chatProvider: chatProvider,
      scrollController: scrollController,
      messageController: messageController,
      messageFocusNode: messageFocusNode,
    );

    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.backgroundTop,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () async {
            final didPop = await Navigator.maybePop(context);
            if (!context.mounted || didPop) {
              return;
            }

            const HomeTabRoute().go(context);
          },
          icon: Icon(Icons.arrow_back_rounded, color: colors.brandPrimary),
        ),
        actions: [
          chatState.maybeWhen(
            data: (state) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ChatParticipantStrip(
                participants: state.participants,
                currentUserId: state.currentUserId,
              ),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: MeshicaGradientBackground(
        topColor: colors.backgroundTop,
        middleColor: colors.backgroundBase,
        bottomColor: colors.backgroundBase,
        child: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: chatState.when(
                loading: () => Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(colors.brandPrimary),
                  ),
                ),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: AlertDialogSheet.error(
                      title: context.t.common.errorTitle,
                      message: resolveErrorMessage(error),
                      actionLabel: context.t.common.retry,
                      onActionPressed: () {
                        unawaited(ref.read(chatProvider.notifier).retry());
                      },
                    ),
                  ),
                ),
                data: (state) {
                  final isSendEnabled =
                      messageController.text.trim().isNotEmpty &&
                      !state.isSending;

                  return Column(
                    children: [
                      if (state.loadMoreError != null)
                        _ChatInlineStatus(
                          message: context.t.chat.loadMoreFailed,
                        ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: _clearChatBodyFocus,
                          child: ChatMessageList(
                            messages: state.messages,
                            participantsByUserId: state.participantsByUserId,
                            scrollController: scrollController,
                            onParticipantPressed: (userId) {
                              UserProfileRoute(userId: userId).push<void>(
                                context,
                              );
                            },
                            onUrlPressed: (url) {
                              unawaited(
                                ref
                                    .read(
                                      openExternalUrlActionProvider.notifier,
                                    )
                                    .run(url),
                              );
                            },
                          ),
                        ),
                      ),
                      ChatBottomArea(
                        controller: messageController,
                        focusNode: messageFocusNode,
                        messageHintText: context.t.chat.messageHint,
                        restaurantRecommendationLabel:
                            context.t.chat.recommendations.restaurant,
                        topicRecommendationLabel:
                            context.t.chat.recommendations.topic,
                        onAddPressed: _handleAddPressed,
                        onSendPressed: () {
                          unawaited(
                            _sendMessage(
                              context,
                              ref,
                              messageController,
                              messageFocusNode,
                              chatProvider,
                            ),
                          );
                        },
                        onMessageSubmitted: (_) {
                          unawaited(
                            _sendMessage(
                              context,
                              ref,
                              messageController,
                              messageFocusNode,
                              chatProvider,
                            ),
                          );
                        },
                        onMessageChanged: (_) {
                          ref.read(chatProvider.notifier).clearSendError();
                        },
                        onRestaurantRecommendationPressed: () {
                          unawaited(
                            ref
                                .read(
                                  requestDestinationRecommendationActionProvider
                                      .notifier,
                                )
                                .run(partyId: resolvedPartyId),
                          );
                        },
                        onTopicRecommendationPressed: () {
                          unawaited(
                            ref
                                .read(
                                  requestTopicRecommendationActionProvider
                                      .notifier,
                                )
                                .run(partyId: resolvedPartyId),
                          );
                        },
                        isAddEnabled: true,
                        isSendEnabled: isSendEnabled,
                        isSending: state.isSending,
                        isRestaurantRecommendationEnabled:
                            !isRequestingDestinationRecommendation,
                        isRestaurantRecommendationLoading:
                            isRequestingDestinationRecommendation,
                        isTopicRecommendationEnabled:
                            !isRequestingTopicRecommendation,
                        isTopicRecommendationLoading:
                            isRequestingTopicRecommendation,
                        sendErrorText: state.sendError == null
                            ? null
                            : resolveErrorMessage(state.sendError!),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendMessage(
    BuildContext context,
    WidgetRef ref,
    TextEditingController messageController,
    FocusNode messageFocusNode,
    ChatPageControllerProvider chatProvider,
  ) async {
    final sent = await ref
        .read(chatProvider.notifier)
        .sendMessage(content: messageController.text);
    if (!context.mounted) {
      return;
    }
    if (sent) {
      messageController.clear();
      messageFocusNode.unfocus();
    }
  }
}

class _ChatInlineStatus extends StatelessWidget {
  const _ChatInlineStatus({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceMuted.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: colors.surfaceBorder.withValues(alpha: 0.45),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.heading.withValues(alpha: 0.78),
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}
