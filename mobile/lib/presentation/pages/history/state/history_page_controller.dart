import 'package:flutter/foundation.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'history_page_controller.g.dart';

Duration? _disableAutoRetry(int _, Object _) => null;
final _httpStatusPattern = RegExp(r'\bHTTP\s+(\d{3})\b', caseSensitive: false);

/// `HistoryPage` のロード状態と再取得を扱う controller です。
// TODO(wataru): 新着 message event を履歴画面でも受けられるように、
// app/session scope の message events provider を購読する。
// event 受信時は HistorySummary.lastMessage を差し替えるか、
// historyPageControllerProvider を invalidate/refresh する。
@Riverpod(retry: _disableAutoRetry)
class HistoryPageController extends _$HistoryPageController {
  Future<void>? _refreshOperation;

  @override
  Future<List<HistorySummary>> build() async {
    return _load();
  }

  /// 履歴一覧を再取得します。
  Future<void> refresh() async {
    return _runRefresh(_refreshInternal);
  }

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

  Future<List<HistorySummary>> _load() async {
    try {
      return await ref.watch(listHistorySummariesUseCaseProvider).execute();
    } on Exception catch (error) {
      _debugPrintHistoryLoadFailure(error);
      rethrow;
    }
  }

  Future<void> _refreshInternal() async {
    state = const AsyncLoading<List<HistorySummary>>();
    state = await AsyncValue.guard(_load);
  }
}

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

String? _resolveHistoryErrorMessage(Exception error) {
  return switch (error) {
    AppException(:final message) when message.trim().isNotEmpty => message,
    FormatException(:final message) when message.trim().isNotEmpty => message,
    _ => _trimmedOrNull(error.toString()),
  };
}

Object? _resolveHistoryErrorCause(Exception error) {
  return switch (error) {
    AppException(:final cause) => cause,
    _ => null,
  };
}

String? _trimmedOrNull(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed == 'null') {
    return null;
  }

  return trimmed;
}
