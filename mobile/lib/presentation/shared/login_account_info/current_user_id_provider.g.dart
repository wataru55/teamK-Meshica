// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_user_id_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ログイン中ユーザーの `userId` を提供する keepAlive provider です。
///
/// auth 実装が未接続のため、現時点では `null` を返します。
/// 後続タスクで identity / session と接続して差し替える前提です。

@ProviderFor(currentUserId)
final currentUserIdProvider = CurrentUserIdProvider._();

/// ログイン中ユーザーの `userId` を提供する keepAlive provider です。
///
/// auth 実装が未接続のため、現時点では `null` を返します。
/// 後続タスクで identity / session と接続して差し替える前提です。

final class CurrentUserIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// ログイン中ユーザーの `userId` を提供する keepAlive provider です。
  ///
  /// auth 実装が未接続のため、現時点では `null` を返します。
  /// 後続タスクで identity / session と接続して差し替える前提です。
  CurrentUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUserIdHash() => r'0caa54f7474b6c5b6723409a5150c9bb5b649b98';
