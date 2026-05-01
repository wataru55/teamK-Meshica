import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';
import 'package:meshica_mobile_app/data/shared/validator/api_contract_field_validator.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

extension ProfileUserMapper on User {
  Profile toProfile({required bool isLoginUser}) {
    return Profile(
      userId: userId,
      name: name,
      organization: OrganizationModel(
        id: organization.id,
        name: organization.orgName,
      ),
      isLoginUser: isLoginUser,
      bio: hasBio() ? bio : null,
      avatarUrl: hasAvatarUrl() ? avatarUrl : null,
    );
  }
}

extension CreateMyAvatarUploadResponseMapper on CreateMyAvatarUploadResponse {
  /// avatar upload 用 presigned POST response を domain model へ変換します。
  ImageUploadPresignedPost toImageUploadPresignedPost() {
    validateApiContractNonEmptyString(
      presignedPostUrl,
      fieldPath: 'CreateMyAvatarUploadResponse.presignedPostUrl',
      cause: this,
    );
    validateApiContractNonEmptyString(
      objectKey,
      fieldPath: 'CreateMyAvatarUploadResponse.objectKey',
      cause: this,
    );
    validateApiContractFieldPresence(
      hasExpiresAt(),
      fieldPath: 'CreateMyAvatarUploadResponse.expiresAt',
      cause: this,
    );
    validateApiContractPositiveInt(
      maxSizeBytes.toInt(),
      fieldPath: 'CreateMyAvatarUploadResponse.maxSizeBytes',
      cause: this,
    );
    validateApiContractNonEmptyString(
      allowedContentType,
      fieldPath: 'CreateMyAvatarUploadResponse.allowedContentType',
      cause: this,
    );
    validateApiContractField(
      formFields.isNotEmpty,
      message: 'CreateMyAvatarUploadResponse.formFields must not be empty',
      cause: this,
    );

    return ImageUploadPresignedPost(
      presignedPostUrl: Uri.parse(presignedPostUrl),
      formFields: Map<String, String>.unmodifiable(formFields),
      objectKey: objectKey,
      expiresAt: DateTime.fromMicrosecondsSinceEpoch(
        expiresAt.seconds.toInt() * Duration.microsecondsPerSecond +
            (expiresAt.nanos ~/ 1000),
        isUtc: true,
      ),
      maxSizeBytes: maxSizeBytes.toInt(),
      allowedContentType: allowedContentType,
    );
  }
}
