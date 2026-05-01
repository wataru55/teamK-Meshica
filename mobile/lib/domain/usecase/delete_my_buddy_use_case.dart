import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';

/// ログイン中ユーザーのバディを解除する use case です。
final class DeleteMyBuddyUseCase {
  const DeleteMyBuddyUseCase(this._repository);

  final BuddyRepository _repository;

  /// ログイン中ユーザーのバディを解除します。
  Future<void> execute() {
    return _repository.deleteMyBuddy();
  }
}
