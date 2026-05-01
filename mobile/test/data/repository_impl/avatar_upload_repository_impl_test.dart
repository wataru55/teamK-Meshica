import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/avatar_upload_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/google/protobuf/timestamp.pb.dart'
    as google_pb;
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/organization.pb.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

void main() {
  group('正常系', () {
    test('createMyAvatarUploadで候補画像をrequestへ詰め、presigned POSTを変換する', () async {
      final expiresAt = DateTime.utc(2026, 5, 1, 12, 0);
      final apiService = _FakeProfileApiService(
        createMyAvatarUploadHandler: (request) async {
          expect(request.filename, 'avatar.png');
          expect(request.contentType, 'image/png');
          expect(request.sizeBytes, fixnum.Int64(123));

          return CreateMyAvatarUploadResponse(
            presignedPostUrl: 'https://example.com/upload',
            formFields: const [MapEntry('key', 'users/u1/avatar.png')],
            objectKey: 'users/u1/avatar.png',
            expiresAt: google_pb.Timestamp.fromDateTime(expiresAt),
            maxSizeBytes: fixnum.Int64(1024),
            allowedContentType: 'image/png',
          );
        },
      );
      final repository = AvatarUploadRepositoryImpl(apiService);

      final presignedPost = await repository.createMyAvatarUpload(
        candidate: _candidate(),
      );

      expect(
        presignedPost,
        ImageUploadPresignedPost(
          presignedPostUrl: Uri.parse('https://example.com/upload'),
          formFields: const {'key': 'users/u1/avatar.png'},
          objectKey: 'users/u1/avatar.png',
          expiresAt: expiresAt,
          maxSizeBytes: 1024,
          allowedContentType: 'image/png',
        ),
      );
    });

    test('finalizeMyAvatarUploadでobjectKeyを送り、UserをProfileへ変換する', () async {
      final apiService = _FakeProfileApiService(
        finalizeMyAvatarUploadHandler: (request) async {
          expect(request.objectKey, 'users/u1/avatar.png');

          return FinalizeMyAvatarUploadResponse(
            user: User(
              userId: 'user-1',
              name: 'Taro',
              bio: 'Hello',
              avatarUrl: 'https://example.com/avatar.png',
              organization: Organization(id: 'org-1', orgName: 'Meshica'),
            ),
          );
        },
      );
      final repository = AvatarUploadRepositoryImpl(apiService);

      final profile = await repository.finalizeMyAvatarUpload(
        objectKey: 'users/u1/avatar.png',
      );

      expect(
        profile,
        const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
          bio: 'Hello',
          avatarUrl: 'https://example.com/avatar.png',
        ),
      );
    });
  });

  group('異常系', () {
    test('createMyAvatarUploadの不正なレスポンスは例外に変換する', () async {
      final apiService = _FakeProfileApiService(
        createMyAvatarUploadHandler: (_) async =>
            CreateMyAvatarUploadResponse(),
      );
      final repository = AvatarUploadRepositoryImpl(apiService);

      await expectLater(
        repository.createMyAvatarUpload(candidate: _candidate()),
        throwsException,
      );
    });
  });
}

ImageUploadCandidate _candidate() {
  return const ImageUploadCandidate(
    filePath: '/tmp/avatar.png',
    filename: 'avatar.png',
    contentType: 'image/png',
    sizeBytes: 123,
  );
}

final class _FakeProfileApiService implements ProfileApiService {
  const _FakeProfileApiService({
    this.createMyAvatarUploadHandler,
    this.finalizeMyAvatarUploadHandler,
  });

  final Future<CreateMyAvatarUploadResponse> Function(
    CreateMyAvatarUploadRequest request,
  )?
  createMyAvatarUploadHandler;
  final Future<FinalizeMyAvatarUploadResponse> Function(
    FinalizeMyAvatarUploadRequest request,
  )?
  finalizeMyAvatarUploadHandler;

  @override
  Future<GetUserProfileResponse> getUserProfile(GetUserProfileRequest request) {
    throw UnimplementedError('getUserProfile is not used');
  }

  @override
  Future<UpdateMyProfileResponse> updateMyProfile(
    UpdateMyProfileRequest request,
  ) {
    throw UnimplementedError('updateMyProfile is not used');
  }

  @override
  Future<CreateMyAvatarUploadResponse> createMyAvatarUpload(
    CreateMyAvatarUploadRequest request,
  ) {
    final handler = createMyAvatarUploadHandler;
    if (handler == null) {
      throw UnimplementedError('createMyAvatarUploadHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<FinalizeMyAvatarUploadResponse> finalizeMyAvatarUpload(
    FinalizeMyAvatarUploadRequest request,
  ) {
    final handler = finalizeMyAvatarUploadHandler;
    if (handler == null) {
      throw UnimplementedError('finalizeMyAvatarUploadHandler is not set');
    }

    return handler(request);
  }
}
