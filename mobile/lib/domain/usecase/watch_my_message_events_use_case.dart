import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';

/// ログイン中ユーザー向けの新着メッセージ event を購読する use case です。
final class WatchMyMessageEventsUseCase {
  const WatchMyMessageEventsUseCase(this._repository);

  final ChatRepository _repository;

  /// current user に届く新着メッセージ stream を返します。
  Stream<ChatMessage> execute({required String currentUserId}) {
    return _repository.watchMyMessageEvents(currentUserId: currentUserId);
  }
}
