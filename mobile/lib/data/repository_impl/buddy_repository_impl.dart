import 'package:meshica_mobile_app/data/repository_impl/buddy_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';

/// `MatchmakingService` のバディ API を domain 契約へ変換する Repository 実装です。
final class BuddyRepositoryImpl implements BuddyRepository {
  const BuddyRepositoryImpl(this._apiService);

  final MatchmakingApiService _apiService;

  @override
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  }) async {
    try {
      final response = await _apiService.createMyInviteCode(
        matchmaking_pb.CreateMyInviteCodeRequest(
          latitude: location.latitude,
          longitude: location.longitude,
        ),
      );

      return response.toBuddyInviteCode();
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }

  @override
  Future<BuddyInfo> createBuddyByInviteCode({
    required String code,
    required DeviceLocation location,
  }) async {
    try {
      final response = await _apiService.createBuddyByInviteCode(
        matchmaking_pb.CreateBuddyByInviteCodeRequest(
          code: code,
          latitude: location.latitude,
          longitude: location.longitude,
        ),
      );

      return response.toBuddyInfo();
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }

  @override
  Future<void> deleteMyBuddy() async {
    try {
      await _apiService.deleteMyBuddy(matchmaking_pb.DeleteMyBuddyRequest());
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }
}
