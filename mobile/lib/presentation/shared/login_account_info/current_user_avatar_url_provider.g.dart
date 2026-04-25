// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_user_avatar_url_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ログイン中ユーザーのアバター画像 URL を提供する keepAlive provider です。
///
/// auth / profile 実装が未接続のため、現時点では `null` を返します。
/// 後続タスクで identity / session と接続して差し替える前提です。

@ProviderFor(currentUserAvatarUrl)
final currentUserAvatarUrlProvider = CurrentUserAvatarUrlProvider._();

/// ログイン中ユーザーのアバター画像 URL を提供する keepAlive provider です。
///
/// auth / profile 実装が未接続のため、現時点では `null` を返します。
/// 後続タスクで identity / session と接続して差し替える前提です。

final class CurrentUserAvatarUrlProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// ログイン中ユーザーのアバター画像 URL を提供する keepAlive provider です。
  ///
  /// auth / profile 実装が未接続のため、現時点では `null` を返します。
  /// 後続タスクで identity / session と接続して差し替える前提です。
  CurrentUserAvatarUrlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserAvatarUrlProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserAvatarUrlHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUserAvatarUrl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUserAvatarUrlHash() =>
    r'7fbc0e2acc1ced743f6447f209a7866ea264f3ba';
