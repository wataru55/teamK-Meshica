import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/history_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/history_api_service.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';

void main() {
  group('正常系', () {
    test('listHistorySummariesでレスポンスのpartiesをドメインモデルへ変換できる', () async {
      final apiService = FakeHistoryApiService(
        listPartiesHandler: (request) async {
          expect(request, isA<ListPartiesRequest>());

          return _listPartiesResponseFromProto3Json({
            'parties': [
              {
                'party': {
                  'id': 'party-1',
                  'createdAtUnixMs': '1710000000000',
                },
                'lastMessage': {
                  'content': 'また行きましょう',
                  'updatedAtUnixMs': '1710003600000',
                },
              },
              {
                'party': {
                  'id': 'party-2',
                  'createdAtUnixMs': '1710100000000',
                },
              },
            ],
          });
        },
      );
      final repository = HistoryRepositoryImpl(apiService);

      final histories = await repository.listHistorySummaries();

      expect(
        histories,
        <HistorySummary>[
          HistorySummary(
            partyId: 'party-1',
            partyCreatedAt: DateTime.fromMillisecondsSinceEpoch(
              1710000000000,
              isUtc: true,
            ),
            lastMessage: HistoryLastMessage(
              content: 'また行きましょう',
              sentAt: DateTime.fromMillisecondsSinceEpoch(
                1710003600000,
                isUtc: true,
              ),
            ),
          ),
          HistorySummary(
            partyId: 'party-2',
            partyCreatedAt: DateTime.fromMillisecondsSinceEpoch(
              1710100000000,
              isUtc: true,
            ),
          ),
        ],
      );
    });

    test('listHistorySummariesでbackendの返却順を維持する', () async {
      final apiService = FakeHistoryApiService(
        listPartiesHandler: (_) async {
          return _listPartiesResponseFromProto3Json({
            'parties': [
              {
                'party': {
                  'id': 'party-3',
                  'createdAtUnixMs': '3',
                },
              },
              {
                'party': {
                  'id': 'party-2',
                  'createdAtUnixMs': '2',
                },
              },
              {
                'party': {
                  'id': 'party-1',
                  'createdAtUnixMs': '1',
                },
              },
            ],
          });
        },
      );
      final repository = HistoryRepositoryImpl(apiService);

      final histories = await repository.listHistorySummaries();

      expect(
        histories.map((history) => history.partyId).toList(),
        <String>['party-3', 'party-2', 'party-1'],
      );
    });
  });

  group('異常系', () {
    test('listHistorySummariesでConnectExceptionをAppExceptionへ変換する', () async {
      late StackTrace expectedStackTrace;
      final apiService = FakeHistoryApiService(
        listPartiesHandler: (_) async {
          try {
            throw connect.ConnectException(
              connect.Code.unavailable,
              'list failed',
            );
          } on connect.ConnectException catch (_, st) {
            expectedStackTrace = st;
            rethrow;
          }
        },
      );
      final repository = HistoryRepositoryImpl(apiService);

      await expectLater(
        repository.listHistorySummaries(),
        throwsA(
          isA<NetworkException>()
              .having(
                (exception) => exception.message,
                'message',
                'list failed',
              )
              .having(
                (exception) => exception.stackTrace,
                'stackTrace',
                same(expectedStackTrace),
              ),
        ),
      );
    });

    test(
      'listHistorySummariesでSocketExceptionをNetworkExceptionへ変換する',
      () async {
        final apiService = FakeHistoryApiService(
          listPartiesHandler: (_) async {
            throw const SocketException('Failed host lookup: ...');
          },
        );
        final repository = HistoryRepositoryImpl(apiService);

        await expectLater(
          repository.listHistorySummaries(),
          throwsA(
            isA<NetworkException>()
                .having(
                  (exception) => exception.message,
                  'message',
                  'Failed host lookup: ...',
                )
                .having(
                  (exception) => exception.cause,
                  'cause',
                  isA<SocketException>(),
                ),
          ),
        );
      },
    );
  });
}

ListPartiesResponse _listPartiesResponseFromProto3Json(
  Map<String, Object?> json,
) {
  final response = ListPartiesResponse();
  response.mergeFromProto3Json(json);
  return response;
}

final class FakeHistoryApiService implements HistoryApiService {
  FakeHistoryApiService({this.listPartiesHandler});

  final Future<ListPartiesResponse> Function(ListPartiesRequest request)?
  listPartiesHandler;

  ListPartiesRequest? lastListPartiesRequest;

  @override
  Future<ListPartiesResponse> listParties(ListPartiesRequest request) {
    lastListPartiesRequest = request;

    final handler = listPartiesHandler;
    if (handler == null) {
      throw UnimplementedError('listPartiesHandler is not set');
    }

    return handler(request);
  }
}
