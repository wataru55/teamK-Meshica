import 'dart:async';

import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'open_external_url_action.g.dart';

/// チャット本文内 URL の外部起動を扱う一過性 action provider です。
@riverpod
class OpenExternalUrlAction extends _$OpenExternalUrlAction {
  Future<void>? _operation;

  @override
  FutureOr<void> build() {}

  /// [url] を外部ブラウザまたは対応アプリで開きます。
  Future<void> run(Uri url) {
    final operation = _operation;
    if (operation != null) {
      return operation;
    }

    late final Future<void> nextOperation;
    nextOperation = _open(url).whenComplete(() {
      if (identical(_operation, nextOperation)) {
        _operation = null;
      }
    });
    _operation = nextOperation;
    return nextOperation;
  }

  Future<void> _open(Uri url) async {
    state = const AsyncLoading<void>();
    final nextState = await AsyncValue.guard(() async {
      await ref.read(openExternalUrlUseCaseProvider).execute(url);
    });
    if (!ref.mounted) {
      return;
    }

    state = nextState;
  }
}
