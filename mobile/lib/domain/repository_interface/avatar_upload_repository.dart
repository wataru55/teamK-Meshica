import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

/// プロフィール avatar upload の create / finalize を扱う domain 契約です。
abstract interface class AvatarUploadRepository {
  /// [candidate] に対する S3 presigned POST 条件を取得します。
  Future<ImageUploadPresignedPost> createMyAvatarUpload({
    required ImageUploadCandidate candidate,
  });

  /// S3 upload 済みの [objectKey] を avatar として採用し、最新プロフィールを返します。
  Future<Profile> finalizeMyAvatarUpload({required String objectKey});
}
