import 'dart:async';

import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';

const _mockLatency = Duration(milliseconds: 220);

final class MockMatchmakingSessionRepository
    implements MatchmakingSessionRepository {
  Object? _pendingSessionToken;

  @override
  Stream<String> startMatchmaking(DeviceLocation location) {
    final token = Object();
    _pendingSessionToken = token;

    late final StreamController<String> controller;
    controller = StreamController<String>(
      onListen: () {
        Future<void>.delayed(_mockLatency, () {
          if (!identical(_pendingSessionToken, token) || controller.isClosed) {
            controller.close();
            return;
          }

          controller.add(MockAppData.sampleGroupId);
          _pendingSessionToken = null;
          controller.close();
        });
      },
      onCancel: () {
        if (identical(_pendingSessionToken, token)) {
          _pendingSessionToken = null;
        }
      },
    );

    return controller.stream;
  }

  @override
  Future<void> cancelMatchmaking() async {
    _pendingSessionToken = null;
    await Future<void>.delayed(_mockLatency);
  }

  @override
  Future<MatchedParty> getMatchedParty({required String partyId}) async {
    await Future<void>.delayed(_mockLatency);

    return MatchedParty(
      partyId: partyId,
      participants: const [
        MatchedPartyParticipant(
          userId: MockAppData.currentUserId,
          name: 'Mock Taro',
          avatarImageUrl: MockAppData.currentUserAvatarUrl,
        ),
        MatchedPartyParticipant(
          userId: MockAppData.otherUserId,
          name: 'Mock Hanako',
          avatarImageUrl: MockAppData.otherUserAvatarUrl,
        ),
        MatchedPartyParticipant(userId: 'mock-user-3', name: 'Mock Jiro'),
        MatchedPartyParticipant(
          userId: 'mock-user-4',
          name: 'Mock Saburo',
        ),
      ],
    );
  }
}
