import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'history_page_controller.g.dart';

/// `HistoryPageController` の自動リトライを無効化します。
Duration? _disableAutoRetry(int _, Object _) => null;

/// debug log に含まれる `HTTP 500` のような status code を抜き出すための pattern です。
final _httpStatusPattern = RegExp(r'\bHTTP\s+(\d{3})\b', caseSensitive: false);

/// `HistoryPage` のロード状態と再取得を扱う controller です。
@Riverpod(retry: _disableAutoRetry)
class HistoryPageController extends _$HistoryPageController {
  // refresh の連打や stream event 起点の再取得が重なったとき、同じ処理に合流させる。
  Future<void>? _refreshOperation;

  // 初期ロード中など、履歴一覧がまだ state にない間に届いた message event を一時的に保持する。
  final List<ChatMessage> _pendingMessageEvents = <ChatMessage>[];

  // build が再実行されても listenSelf を二重登録しないための guard。
  bool _hasPendingMessageEventsFlushListener = false;

  // build が再実行されても共有 message event listener を二重登録しないための guard。
  bool _hasMessageEventsListener = false;

  // 同じ message event を複数回反映しないよう、最後に処理した連番を保持する。
  int _lastHandledMessageEventSequence = 0;

  /// 初期表示用の履歴一覧を取得し、ロード中に届いた message event も反映します。
  @override
  Future<List<HistorySummary>> build() async {
    _ensurePendingMessageEventsFlushListener();
    _ensureMessageEventsListener();

    final summaries = await _load();
    final result = _applyPendingMessageEvents(summaries);
    if (result.shouldRefresh) {
      scheduleMicrotask(() {
        if (!ref.mounted) {
          return;
        }

        refresh().ignore();
      });
    }

    return result.summaries;
  }

  /// 履歴一覧を再取得します。
  Future<void> refresh() async {
    return _runRefresh(_refreshInternal);
  }

  /// 実行中の refresh があればそれを返し、同時に複数の再取得を走らせないようにします。
  Future<void> _runRefresh(Future<void> Function() operationBuilder) async {
    final refreshOperation = _refreshOperation;
    if (refreshOperation != null) {
      return refreshOperation;
    }

    final operation = operationBuilder();
    _refreshOperation = operation;
    try {
      await operation;
    } finally {
      if (identical(_refreshOperation, operation)) {
        _refreshOperation = null;
      }
    }
  }

  /// 履歴一覧を usecase から取得し、debug build では失敗内容をログへ出します。
  Future<List<HistorySummary>> _load() async {
    try {
      return await ref.watch(listHistorySummariesUseCaseProvider).execute();
    } on Exception catch (error) {
      _debugPrintHistoryLoadFailure(error);
      rethrow;
    }
  }

  /// 画面を loading に戻して履歴一覧を再取得し、保留中の message event も反映します。
  Future<void> _refreshInternal() async {
    state = const AsyncLoading<List<HistorySummary>>();
    final nextState = await AsyncValue.guard(_load);
    if (!ref.mounted) {
      return;
    }

    final summaries = nextState.asData?.value;
    if (summaries == null) {
      state = nextState;
      return;
    }

    final result = _applyPendingMessageEvents(summaries);
    state = AsyncValue.data(result.summaries);
    if (result.shouldRefresh) {
      refresh().ignore();
    }
  }

  /// state が data になったタイミングで、保留中の message event を履歴一覧へ反映します。
  void _ensurePendingMessageEventsFlushListener() {
    if (_hasPendingMessageEventsFlushListener) {
      return;
    }

    _hasPendingMessageEventsFlushListener = true;
    listenSelf((_, next) {
      if (next.asData == null) {
        return;
      }

      _flushPendingMessageEvents();
    });
  }

  /// session scope の共有メッセージイベントを履歴一覧へ反映します。
  void _ensureMessageEventsListener() {
    if (_hasMessageEventsListener) {
      return;
    }

    _hasMessageEventsListener = true;
    ref.listen<MessageEventsState>(
      messageEventsControllerProvider,
      _handleMessageEventsState,
      fireImmediately: true,
    );
  }

  /// 共有 message event の接続状態と最新 message を受け取り、履歴一覧へ反映します。
  void _handleMessageEventsState(
    MessageEventsState? previous,
    MessageEventsState next,
  ) {
    if (previous?.status == MessageEventsStatus.reconnecting &&
        next.status == MessageEventsStatus.connected) {
      refresh().ignore();
    }

    final latestMessage = next.latestMessage;
    if (latestMessage == null ||
        next.eventSequence <= _lastHandledMessageEventSequence) {
      return;
    }

    _lastHandledMessageEventSequence = next.eventSequence;
    _handleMessageEvent(latestMessage);
  }

  /// 受信した message event を現在の履歴一覧へ反映します。
  /// 対象 party が一覧にない場合は、一覧自体が古い可能性があるため再取得します。
  void _handleMessageEvent(ChatMessage message) {
    final currentState = state.asData?.value;
    if (currentState == null) {
      _pendingMessageEvents.add(message);
      return;
    }

    final nextSummaries = _mergeMessageEvent(currentState, message);
    if (nextSummaries == null) {
      refresh().ignore();
      return;
    }

    state = AsyncValue.data(nextSummaries);
  }

  /// state が data になったあと、ロード中に受け取っていた message event をまとめて反映します。
  void _flushPendingMessageEvents() {
    if (_pendingMessageEvents.isEmpty || !ref.mounted) {
      return;
    }

    final currentState = state.asData?.value;
    if (currentState == null) {
      return;
    }

    final result = _applyPendingMessageEvents(currentState);
    state = AsyncValue.data(result.summaries);
    if (result.shouldRefresh) {
      refresh().ignore();
    }
  }

  /// 保留中の message event を順番に反映し、一覧再取得が必要かも合わせて返します。
  ({List<HistorySummary> summaries, bool shouldRefresh})
  _applyPendingMessageEvents(List<HistorySummary> summaries) {
    if (_pendingMessageEvents.isEmpty) {
      return (summaries: summaries, shouldRefresh: false);
    }

    final pendingEvents = _pendingMessageEvents.toList(growable: false);
    _pendingMessageEvents.clear();

    var nextSummaries = summaries;
    var shouldRefresh = false;
    for (final message in pendingEvents) {
      final mergedSummaries = _mergeMessageEvent(nextSummaries, message);
      if (mergedSummaries == null) {
        shouldRefresh = true;
        continue;
      }

      nextSummaries = mergedSummaries;
    }

    return (summaries: nextSummaries, shouldRefresh: shouldRefresh);
  }

  /// message event の party が履歴一覧にあれば、最新メッセージを更新して先頭へ移動します。
  List<HistorySummary>? _mergeMessageEvent(
    List<HistorySummary> currentState,
    ChatMessage message,
  ) {
    final targetIndex = currentState.indexWhere(
      (summary) => summary.partyId == message.partyId,
    );
    if (targetIndex == -1) {
      return null;
    }

    final nextSummaries = currentState.toList(growable: true);
    final targetSummary = nextSummaries.removeAt(targetIndex);
    nextSummaries.insert(
      0,
      targetSummary.copyWith(
        lastMessage: HistoryLastMessage(
          content: message.content,
          sentAt: message.lastUpdatedAt,
        ),
      ),
    );

    return nextSummaries;
  }
}

/// debug build だけで、履歴取得失敗の型・status code・message・cause を出力します。
void _debugPrintHistoryLoadFailure(Exception error) {
  if (!kDebugMode) {
    return;
  }

  final lines = <String>[
    'HistoryPageController load failed',
    'type: ${error.runtimeType}',
    if (_resolveHistoryStatusCode(error) case final statusCode?)
      'statusCode: $statusCode',
    if (_resolveHistoryErrorMessage(error) case final message?)
      'message: $message',
    if (_resolveHistoryErrorCause(error) case final cause?) 'cause: $cause',
  ];

  debugPrint(lines.join('\n'));
}

/// 例外 message から HTTP status code を抽出します。
int? _resolveHistoryStatusCode(Exception error) {
  final source = switch (error) {
    AppException(:final message) => message,
    _ => error.toString(),
  };
  final match = _httpStatusPattern.firstMatch(source);
  if (match == null) {
    return null;
  }

  return int.tryParse(match.group(1)!);
}

/// debug log に出すための error message を、例外型ごとの保持場所から取り出します。
String? _resolveHistoryErrorMessage(Exception error) {
  return switch (error) {
    AppException(:final message) when message.trim().isNotEmpty => message,
    FormatException(:final message) when message.trim().isNotEmpty => message,
    _ => _trimmedOrNull(error.toString()),
  };
}

/// AppException が保持している元例外を debug log 用に取り出します。
Object? _resolveHistoryErrorCause(Exception error) {
  return switch (error) {
    AppException(:final cause) => cause,
    _ => null,
  };
}

/// 空文字や文字列化された `null` を debug log に出さないようにします。
String? _trimmedOrNull(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed == 'null') {
    return null;
  }

  return trimmed;
}
