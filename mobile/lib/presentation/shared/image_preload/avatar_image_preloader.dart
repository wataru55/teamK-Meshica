import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// アバター画像の cache warmup を担う presentation 専用の抽象です。
abstract interface class AvatarImagePreloader {
  /// ネットワーク画像を先読みし、表示直前のちらつきを抑えます。
  ///
  /// 個別 URL の読み込み失敗は non-fatal とし、全体の完了は継続します。
  Future<void> preloadNetworkImages(List<String> urls);
}

/// アバター画像 preloader の実装を注入する provider です。
final avatarImagePreloaderProvider = Provider<AvatarImagePreloader>(
  (_) => const FlutterAvatarImagePreloader(),
);

/// `ImageProvider.resolve` を使ってネットワーク画像を先読みする実装です。
final class FlutterAvatarImagePreloader implements AvatarImagePreloader {
  const FlutterAvatarImagePreloader();

  @override
  Future<void> preloadNetworkImages(List<String> urls) async {
    final normalizedUrls = urls
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .toSet()
        .toList(growable: false);

    for (final url in normalizedUrls) {
      await Future<void>.sync(() => _preloadNetworkImage(url)).catchError((
        Object _,
        StackTrace _,
      ) {
        return;
      });
    }
  }

  Future<void> _preloadNetworkImage(String url) async {
    final imageStream = NetworkImage(url).resolve(const ImageConfiguration());
    final completer = Completer<void>();
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (image, synchronousCall) {
        if (!completer.isCompleted) {
          completer.complete();
        }
        imageStream.removeListener(listener);
      },
      onError: (Object error, StackTrace? stackTrace) {
        if (!completer.isCompleted) {
          completer.complete();
        }
        imageStream.removeListener(listener);
      },
    );

    imageStream.addListener(listener);
    await completer.future;
  }
}
