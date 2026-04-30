import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'current_user_id_provider.g.dart';

/// ログイン中ユーザーの `userId` を提供する keepAlive provider です。
@Riverpod(keepAlive: true)
String? currentUserId(Ref ref) {
  return ref.watch(authSessionControllerProvider)?.userId;
}
