import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:http2/transport.dart' as http2;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';

void main() {
  group('mapRepositoryException', () {
    test('maps connect codes to app exception types', () {
      final stackTrace = StackTrace.fromString('repository stack trace');
      final cases = <connect.Code, Type>{
        connect.Code.canceled: RequestCanceledException,
        connect.Code.deadlineExceeded: NetworkException,
        connect.Code.unavailable: NetworkException,
        connect.Code.unauthenticated: AuthException,
        connect.Code.permissionDenied: PermissionException,
        connect.Code.notFound: NotFoundException,
        connect.Code.invalidArgument: ValidationException,
        connect.Code.outOfRange: ValidationException,
        connect.Code.alreadyExists: DomainException,
        connect.Code.resourceExhausted: DomainException,
        connect.Code.failedPrecondition: DomainException,
        connect.Code.aborted: DomainException,
        connect.Code.unknown: UnknownDomainException,
        connect.Code.unimplemented: UnknownDomainException,
        connect.Code.internal: UnknownDomainException,
        connect.Code.dataLoss: UnknownDomainException,
      };

      for (final entry in cases.entries) {
        final exception = connect.ConnectException(entry.key, 'request failed');

        final mapped = mapRepositoryException(exception, stackTrace);

        expect(
          mapped.runtimeType,
          entry.value,
          reason: 'unexpected mapping for ${entry.key}',
        );
        expect(mapped.message, 'request failed');
        expect(mapped.cause, same(exception));
        expect(mapped.stackTrace, same(stackTrace));
      }
    });

    test('falls back to connect toString when message is empty', () {
      final stackTrace = StackTrace.fromString('repository stack trace');
      final exception = connect.ConnectException(connect.Code.notFound, '');

      final mapped = mapRepositoryException(exception, stackTrace);

      expect(mapped, isA<NotFoundException>());
      expect(mapped.message, exception.toString());
    });

    test('wraps non connect exceptions as unknown domain exceptions', () {
      final stackTrace = StackTrace.fromString('repository stack trace');
      const exception = FormatException('invalid payload');

      final mapped = mapRepositoryException(exception, stackTrace);

      expect(mapped, isA<UnknownDomainException>());
      expect(mapped.message, exception.toString());
      expect(mapped.cause, same(exception));
      expect(mapped.stackTrace, same(stackTrace));
    });

    test('passes through app exceptions without remapping', () {
      final stackTrace = StackTrace.fromString('repository stack trace');
      const exception = ValidationException(message: 'already mapped');

      final mapped = mapRepositoryException(exception, stackTrace);

      expect(mapped, same(exception));
    });

    test('maps raw http2 TransportConnectionException to NetworkException', () {
      final stackTrace = StackTrace.fromString('repository stack trace');
      final exception = http2.TransportConnectionException(
        10,
        'Connection is being forcefully terminated.',
      );

      final mapped = mapRepositoryException(exception, stackTrace);

      expect(mapped, isA<NetworkException>());
      expect(mapped.cause, same(exception));
      expect(mapped.stackTrace, same(stackTrace));
      expect(mapped.message, isNotEmpty);
    });

    test('maps ConnectException.unknown with TransportException cause to '
        'NetworkException', () {
      final stackTrace = StackTrace.fromString('repository stack trace');
      final transport = http2.TransportConnectionException(
        10,
        'Connection is being forcefully terminated.',
      );
      final exception = connect.ConnectException(
        connect.Code.unknown,
        'HTTP/2 error: Connection error',
        cause: transport,
      );

      final mapped = mapRepositoryException(exception, stackTrace);

      expect(mapped, isA<NetworkException>());
      expect(
        mapped.cause,
        same(transport),
        reason: 'transport cause must be preserved for debugging',
      );
      expect(mapped.stackTrace, same(stackTrace));
    });

    test('keeps ConnectException.unknown without transport cause as '
        'UnknownDomainException', () {
      final stackTrace = StackTrace.fromString('repository stack trace');
      final exception = connect.ConnectException(
        connect.Code.unknown,
        'unknown failure',
      );

      final mapped = mapRepositoryException(exception, stackTrace);

      expect(mapped, isA<UnknownDomainException>());
      expect(mapped.cause, same(exception));
    });
  });
}
