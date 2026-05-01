import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/external_url_launcher_repository_impl.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

void main() {
  group('正常系', () {
    test('外部アプリ起動modeでurl_launcherへURLを渡す', () async {
      Uri? launchedUrl;
      url_launcher.LaunchMode? launchMode;
      final repository = ExternalUrlLauncherRepositoryImpl(
        launchUrl: (url, {required mode}) async {
          launchedUrl = url;
          launchMode = mode;
          return true;
        },
      );

      await repository.open(Uri.parse('https://example.com/lunch'));

      expect(launchedUrl, Uri.parse('https://example.com/lunch'));
      expect(launchMode, url_launcher.LaunchMode.externalApplication);
    });
  });

  group('異常系', () {
    test('url_launcherがfalseを返した場合はUnknownDomainExceptionへ変換する', () async {
      final repository = ExternalUrlLauncherRepositoryImpl(
        launchUrl: (_, {required mode}) async => false,
      );

      expect(
        repository.open(Uri.parse('https://example.com/lunch')),
        throwsA(isA<UnknownDomainException>()),
      );
    });

    test('PlatformExceptionはUnknownDomainExceptionへ変換する', () async {
      final cause = PlatformException(
        code: 'ACTIVITY_NOT_FOUND',
        message: 'activity not found',
      );
      final repository = ExternalUrlLauncherRepositoryImpl(
        launchUrl: (_, {required mode}) async => throw cause,
      );

      expect(
        repository.open(Uri.parse('https://example.com/lunch')),
        throwsA(
          isA<UnknownDomainException>()
              .having(
                (exception) => exception.message,
                'message',
                cause.message,
              )
              .having((exception) => exception.cause, 'cause', cause),
        ),
      );
    });
  });
}
