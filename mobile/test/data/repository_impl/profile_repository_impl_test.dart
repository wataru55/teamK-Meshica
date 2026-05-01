import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/profile_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/organization.pb.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

void main() {
  group('正常系', () {
    test('getUserProfileでレスポンスのuserをドメインモデルへ変換できる', () async {
      final apiService = FakeProfileApiService(
        getUserProfileHandler: (request) async {
          expect(request.userId, 'user-1');

          return GetUserProfileResponse(
            user: User(
              userId: 'user-1',
              name: 'Taro',
              bio: 'Hello',
              avatarUrl: 'https://example.com/avatars/taro.png',
              organization: Organization(id: 'org-1', orgName: 'Meshica'),
            ),
            isLoginUser: false,
          );
        },
      );
      final repository = ProfileRepositoryImpl(apiService);

      final profile = await repository.getUserProfile(userId: 'user-1');

      expect(
        profile,
        const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: false,
          bio: 'Hello',
          avatarUrl: 'https://example.com/avatars/taro.png',
        ),
      );
    });

    test('updateMyProfileでレスポンスのuserを同じドメインモデルへ変換できる', () async {
      final apiService = FakeProfileApiService(
        updateMyProfileHandler: (request) async {
          expect(request.hasName(), isTrue);
          expect(request.name, 'Hanako');

          return UpdateMyProfileResponse(
            user: User(
              userId: 'user-2',
              name: 'Hanako',
              organization: Organization(id: 'org-2', orgName: 'Meshica Lab'),
            ),
          );
        },
      );
      final repository = ProfileRepositoryImpl(apiService);

      final profile = await repository.updateMyProfile(
        const ProfileUpdateInput(name: 'Hanako'),
      );

      expect(
        profile,
        const Profile(
          userId: 'user-2',
          name: 'Hanako',
          organization: OrganizationModel(id: 'org-2', name: 'Meshica Lab'),
          isLoginUser: true,
        ),
      );
    });

    test('updateMyProfileで未変更フィールドをリクエストへ含めない', () async {
      final apiService = FakeProfileApiService(
        updateMyProfileHandler: (request) async {
          return UpdateMyProfileResponse(
            user: User(
              userId: 'user-1',
              name: 'Updated',
              organization: Organization(id: 'org-1', orgName: 'Meshica'),
            ),
          );
        },
      );
      final repository = ProfileRepositoryImpl(apiService);

      await repository.updateMyProfile(
        const ProfileUpdateInput(name: 'Updated'),
      );

      final request = apiService.lastUpdateMyProfileRequest;
      expect(request, isNotNull);
      expect(request!.hasName(), isTrue);
      expect(request.name, 'Updated');
      expect(request.hasBio(), isFalse);
    });

    test('updateMyProfileで空文字のbio更新をfield presence付きで送信できる', () async {
      final apiService = FakeProfileApiService(
        updateMyProfileHandler: (request) async {
          return UpdateMyProfileResponse(
            user: User(
              userId: 'user-1',
              name: 'Taro',
              bio: '',
              organization: Organization(id: 'org-1', orgName: 'Meshica'),
            ),
          );
        },
      );
      final repository = ProfileRepositoryImpl(apiService);

      await repository.updateMyProfile(const ProfileUpdateInput(bio: ''));

      final request = apiService.lastUpdateMyProfileRequest;
      expect(request, isNotNull);
      expect(request!.hasName(), isFalse);
      expect(request.hasBio(), isTrue);
      expect(request.bio, '');
    });
  });

  group('異常系', () {
    test('getUserProfileでApiServiceの例外をそのまま伝播する', () async {
      final apiService = FakeProfileApiService(
        getUserProfileHandler: (_) async {
          throw StateError('get failed');
        },
      );
      final repository = ProfileRepositoryImpl(apiService);

      await expectLater(
        repository.getUserProfile(userId: 'user-1'),
        throwsA(isA<StateError>()),
      );
    });

    test('updateMyProfileでApiServiceの例外をそのまま伝播する', () async {
      final apiService = FakeProfileApiService(
        updateMyProfileHandler: (_) async {
          throw StateError('update failed');
        },
      );
      final repository = ProfileRepositoryImpl(apiService);

      await expectLater(
        repository.updateMyProfile(const ProfileUpdateInput(name: 'Hanako')),
        throwsA(isA<StateError>()),
      );
    });
  });
}

final class FakeProfileApiService implements ProfileApiService {
  FakeProfileApiService({
    this.getUserProfileHandler,
    this.updateMyProfileHandler,
  });

  final Future<GetUserProfileResponse> Function(GetUserProfileRequest request)?
  getUserProfileHandler;
  final Future<UpdateMyProfileResponse> Function(
    UpdateMyProfileRequest request,
  )?
  updateMyProfileHandler;

  GetUserProfileRequest? lastGetUserProfileRequest;
  UpdateMyProfileRequest? lastUpdateMyProfileRequest;

  @override
  Future<GetUserProfileResponse> getUserProfile(GetUserProfileRequest request) {
    lastGetUserProfileRequest = request;

    final handler = getUserProfileHandler;
    if (handler == null) {
      throw UnimplementedError('getUserProfileHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<UpdateMyProfileResponse> updateMyProfile(
    UpdateMyProfileRequest request,
  ) {
    lastUpdateMyProfileRequest = request;

    final handler = updateMyProfileHandler;
    if (handler == null) {
      throw UnimplementedError('updateMyProfileHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<CreateMyAvatarUploadResponse> createMyAvatarUpload(
    CreateMyAvatarUploadRequest request,
  ) {
    throw UnimplementedError('createMyAvatarUpload is not used');
  }

  @override
  Future<FinalizeMyAvatarUploadResponse> finalizeMyAvatarUpload(
    FinalizeMyAvatarUploadRequest request,
  ) {
    throw UnimplementedError('finalizeMyAvatarUpload is not used');
  }
}
