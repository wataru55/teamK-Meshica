import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/profile_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/avatar_upload_repository.dart';

/// avatar upload 用 API を domain 契約へ変換する Repository 実装です。
final class AvatarUploadRepositoryImpl implements AvatarUploadRepository {
  const AvatarUploadRepositoryImpl(this._apiService);

  final ProfileApiService _apiService;

  @override
  Future<ImageUploadPresignedPost> createMyAvatarUpload({
    required ImageUploadCandidate candidate,
  }) async {
    try {
      final response = await _apiService.createMyAvatarUpload(
        CreateMyAvatarUploadRequest(
          filename: candidate.filename,
          contentType: candidate.contentType,
          sizeBytes: fixnum.Int64(candidate.sizeBytes),
        ),
      );

      return response.toImageUploadPresignedPost();
    } on AppException {
      rethrow;
    } on Exception catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        mapRepositoryException(exception, stackTrace),
        stackTrace,
      );
    }
  }

  @override
  Future<Profile> finalizeMyAvatarUpload({required String objectKey}) async {
    try {
      final response = await _apiService.finalizeMyAvatarUpload(
        FinalizeMyAvatarUploadRequest(objectKey: objectKey),
      );

      return response.user.toProfile(isLoginUser: true);
    } on AppException {
      rethrow;
    } on Exception catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        mapRepositoryException(exception, stackTrace),
        stackTrace,
      );
    }
  }
}
