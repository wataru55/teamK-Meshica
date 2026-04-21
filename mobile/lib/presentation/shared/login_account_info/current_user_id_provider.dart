import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'current_user_id_provider.g.dart';

/// ログイン中ユーザーの `userId` を提供する keepAlive provider です。
///
/// auth 実装が未接続のため、現時点では `null` を返します。
/// 後続タスクで identity / session と接続して差し替える前提です。
@Riverpod(keepAlive: true)
String? currentUserId(Ref ref) {
  return null;
}
