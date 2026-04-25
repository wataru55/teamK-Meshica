import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'current_user_avatar_url_provider.g.dart';

/// ログイン中ユーザーのアバター画像 URL を提供する keepAlive provider です。
///
/// auth / profile 実装が未接続のため、現時点では `null` を返します。
/// 後続タスクで identity / session と接続して差し替える前提です。
@Riverpod(keepAlive: true)
String? currentUserAvatarUrl(Ref ref) {
  return null;
}
