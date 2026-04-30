import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.spec.dart'
    as specs;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/providers.dart';

void main() {
  group('正常系', () {
    test('Connect実装からactivity streamとbuddy 3 RPCを呼べる', () async {
      final unaryTransport = _RecordingTransport(
        unaryHandlers: {
          specs.MatchmakingService.getMyMatchmakingStatus.procedure: (_) =>
              GetMyMatchmakingStatusResponse(),
          specs.MatchmakingService.createMyInviteCode.procedure: (_) =>
              CreateMyInviteCodeResponse(code: '123456'),
          specs.MatchmakingService.createBuddyByInviteCode.procedure: (_) =>
              CreateBuddyByInviteCodeResponse(),
          specs.MatchmakingService.deleteMyBuddy.procedure: (_) =>
              DeleteMyBuddyResponse(),
        },
      );
      final streamingTransport = _RecordingTransport(
        streamHandlers: {
          specs.MatchmakingService.subscribeMyMatchmakingStatus.procedure:
              (_) => [SubscribeMyMatchmakingStatusResponse()],
        },
      );
      final service = ConnectMatchmakingApiService(
        unaryClient: MatchmakingServiceClient(unaryTransport),
        streamingClient: MatchmakingServiceClient(streamingTransport),
      );

      await service.getMyMatchmakingStatus(GetMyMatchmakingStatusRequest());
      await expectLater(
        service.subscribeMyMatchmakingStatus(
          SubscribeMyMatchmakingStatusRequest(),
        ),
        emits(isA<SubscribeMyMatchmakingStatusResponse>()),
      );
      final inviteCode = await service.createMyInviteCode(
        CreateMyInviteCodeRequest(latitude: 35.0, longitude: 139.0),
      );
      await service.createBuddyByInviteCode(
        CreateBuddyByInviteCodeRequest(
          code: '123456',
          latitude: 35.0,
          longitude: 139.0,
        ),
      );
      await service.deleteMyBuddy(DeleteMyBuddyRequest());

      expect(inviteCode.code, '123456');
      expect(unaryTransport.calledProcedures, [
        specs.MatchmakingService.getMyMatchmakingStatus.procedure,
        specs.MatchmakingService.createMyInviteCode.procedure,
        specs.MatchmakingService.createBuddyByInviteCode.procedure,
        specs.MatchmakingService.deleteMyBuddy.procedure,
      ]);
      expect(streamingTransport.calledProcedures, [
        specs.MatchmakingService.subscribeMyMatchmakingStatus.procedure,
      ]);
    });

    test('Providerはunary RPCとstreaming RPCを専用transportへ分ける', () async {
      final unaryTransport = _RecordingTransport(
        unaryHandlers: {
          specs.MatchmakingService.createMyInviteCode.procedure: (_) =>
              CreateMyInviteCodeResponse(code: '654321'),
        },
      );
      final streamingTransport = _RecordingTransport(
        streamHandlers: {
          specs.MatchmakingService.subscribeMyMatchmakingStatus.procedure:
              (_) => [SubscribeMyMatchmakingStatusResponse()],
        },
      );
      final container = ProviderContainer(
        overrides: [
          connectUnaryTransportProvider.overrideWithValue(unaryTransport),
          connectStreamingTransportProvider.overrideWithValue(
            streamingTransport,
          ),
        ],
      );
      addTearDown(container.dispose);
      final service = container.read(matchmakingApiServiceProvider);

      await service.createMyInviteCode(
        CreateMyInviteCodeRequest(latitude: 35.0, longitude: 139.0),
      );
      await service
          .subscribeMyMatchmakingStatus(SubscribeMyMatchmakingStatusRequest())
          .drain<void>();

      expect(unaryTransport.calledProcedures, [
        specs.MatchmakingService.createMyInviteCode.procedure,
      ]);
      expect(streamingTransport.calledProcedures, [
        specs.MatchmakingService.subscribeMyMatchmakingStatus.procedure,
      ]);
    });
  });
}

final class _RecordingTransport implements connect.Transport {
  _RecordingTransport({
    this.unaryHandlers = const {},
    this.streamHandlers = const {},
  });

  final Map<String, Object Function(Object input)> unaryHandlers;
  final Map<String, Iterable<Object> Function(Object input)> streamHandlers;
  final calledProcedures = <String>[];

  @override
  Future<connect.UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    connect.Spec<I, O> spec,
    I input, [
    connect.CallOptions? options,
  ]) async {
    calledProcedures.add(spec.procedure);
    final handler = unaryHandlers[spec.procedure];
    if (handler == null) {
      throw UnimplementedError('${spec.procedure} unary handler is not set');
    }

    return connect.UnaryResponse<I, O>(
      spec,
      connect.Headers(),
      handler(input) as O,
      connect.Headers(),
    );
  }

  @override
  Future<connect.StreamResponse<I, O>>
  stream<I extends Object, O extends Object>(
    connect.Spec<I, O> spec,
    Stream<I> input, [
    connect.CallOptions? options,
  ]) async {
    calledProcedures.add(spec.procedure);
    final handler = streamHandlers[spec.procedure];
    if (handler == null) {
      throw UnimplementedError('${spec.procedure} stream handler is not set');
    }

    final request = await input.first;
    return connect.StreamResponse<I, O>(
      spec,
      connect.Headers(),
      Stream<O>.fromIterable(handler(request).cast<O>()),
      connect.Headers(),
    );
  }
}
