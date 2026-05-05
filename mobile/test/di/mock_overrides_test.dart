import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/di/mock_overrides.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_avatar_url_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mockLastUpdatedAt = DateTime.utc(2026, 4, 23);

  test('createMockOverrides で currentUser 情報と repository が差し替わる', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final overrides = await createMockOverrides();
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);

    final currentUserId = container.read(currentUserIdProvider);
    final currentUserAvatarUrl = container.read(currentUserAvatarUrlProvider);
    final chatRepository = container.read(chatRepositoryProvider);
    final destinationRecommendationRepository = container.read(
      destinationRecommendationRepositoryProvider,
    );
    final authRepository = container.read(authRepositoryProvider);
    final deviceLocationRepository = container.read(
      deviceLocationRepositoryProvider,
    );
    final imageUploadRepository = container.read(imageUploadRepositoryProvider);
    final avatarUploadRepository = container.read(
      avatarUploadRepositoryProvider,
    );
    final historyRepository = container.read(historyRepositoryProvider);
    final matchmakingSessionRepository = container.read(
      matchmakingSessionRepositoryProvider,
    );
    final profileRepository = container.read(profileRepositoryProvider);
    final histories = await historyRepository.listHistorySummaries();
    final partyId = await matchmakingSessionRepository
        .startMatchmaking(
          const DeviceLocation(latitude: 35.681236, longitude: 139.767125),
        )
        .single;
    final matchedParty = await matchmakingSessionRepository.getMatchedParty(
      partyId: partyId,
    );
    final matchmakingRepository = container.read(matchmakingRepositoryProvider);
    final userActivityStatusRepository = container.read(
      userActivityStatusRepositoryProvider,
    );
    final overallMatchingStatusRepository = container.read(
      overallMatchingStatusRepositoryProvider,
    );
    final profile = await profileRepository.getUserProfile(
      userId: MockAppData.currentUserId,
    );
    final chatMessages = await chatRepository.listPartyMessages(
      partyId: MockAppData.sampleGroupId,
      currentUserId: MockAppData.currentUserId,
    );
    final chatParticipants = await chatRepository.listPartyParticipants(
      partyId: MockAppData.sampleGroupId,
    );
    final destinationRecommendationOutcome =
        await destinationRecommendationRepository
            .requestDestinationRecommendation(
              partyId: MockAppData.sampleGroupId,
            )
            .last;
    final loginRequest = await authRepository.startLogin(
      email: 'mock@cyberagent.co.jp',
    );
    final callbackUrl = await authRepository.requestAuthorization(loginRequest);
    final loginResult = await authRepository.completeAuthorizationCallback(
      callbackUrl,
    );
    final accessToken = await authRepository.ensureValidAccessToken();
    final deviceLocation = await deviceLocationRepository
        .fetchCurrentDeviceLocation();
    await imageUploadRepository.upload(
      candidate: const ImageUploadCandidate(
        filePath: '/tmp/avatar.png',
        filename: 'avatar.png',
        contentType: 'image/png',
        sizeBytes: 3,
      ),
      presignedPost: ImageUploadPresignedPost(
        presignedPostUrl: Uri.parse('https://example.com/upload'),
        formFields: const {'key': 'users/u1/avatar.png'},
        objectKey: 'users/u1/avatar.png',
        expiresAt: DateTime.utc(2026, 4, 30, 12, 5),
        maxSizeBytes: 1024,
        allowedContentType: 'image/png',
      ),
    );
    final avatarPresignedPost = await avatarUploadRepository
        .createMyAvatarUpload(
          candidate: const ImageUploadCandidate(
            filePath: '/tmp/avatar.png',
            filename: 'avatar.png',
            contentType: 'image/png',
            sizeBytes: 3,
          ),
        );
    final avatarProfile = await avatarUploadRepository.finalizeMyAvatarUpload(
      objectKey: avatarPresignedPost.objectKey,
    );
    final matchmakingStatus = await matchmakingRepository
        .getMyMatchmakingStatus();
    final userActivityStatus = await userActivityStatusRepository
        .getMyActivityStatus();
    final overallMatchingStatus = await overallMatchingStatusRepository
        .watchOverallMatchingStatus()
        .first;

    expect(currentUserId, MockAppData.currentUserId);
    expect(currentUserAvatarUrl, MockAppData.currentUserAvatarUrl);
    expect(chatMessages, isNotEmpty);
    expect(chatParticipants, isNotEmpty);
    expect(
      destinationRecommendationOutcome,
      DestinationRecommendationOutcome.succeeded,
    );
    expect(histories, isNotEmpty);
    expect(partyId, MockAppData.sampleGroupId);
    expect(matchedParty.participants, isNotEmpty);
    expect(loginResult.session.userId, MockAppData.currentUserId);
    expect(accessToken, 'mock-access-token');
    expect(
      deviceLocation,
      const DeviceLocation(latitude: 35.681236, longitude: 139.767125),
    );
    expect(profile.isLoginUser, isTrue);
    expect(avatarProfile.isLoginUser, isTrue);
    expect(avatarPresignedPost.allowedContentType, 'image/png');
    expect(matchmakingStatus, MatchmakingStatus.waiting);
    expect(
      userActivityStatus,
      const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
    );
    expect(
      overallMatchingStatus,
      OverallMatchingStatus(
        waitingUserCount: 248,
        lastUpdatedAt: mockLastUpdatedAt,
      ),
    );
  });
}
