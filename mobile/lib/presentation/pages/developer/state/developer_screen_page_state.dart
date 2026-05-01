import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';

part 'developer_screen_page_state.freezed.dart';

/// 開発者画面の表示値と保存中状態をまとめる state です。
@freezed
abstract class DeveloperScreenPageState with _$DeveloperScreenPageState {
  const factory DeveloperScreenPageState({
    required String appMode,
    required String apiBaseUrl,
    required String authRedirectUri,
    required DeveloperStorageSnapshot storageSnapshot,
    String? currentUserId,
    String? currentUserAvatarUrl,
    PickedLocalImageFile? pickedTestImage,
    PickedLocalImageFile? editedTestImage,
    @Default(false) bool isSaving,
    @Default(false) bool isPickingTestImage,
    @Default(false) bool isEditingTestImage,
    String? saveErrorMessage,
    String? pickImageErrorMessage,
    String? editImageErrorMessage,
  }) = _DeveloperScreenPageState;
}
