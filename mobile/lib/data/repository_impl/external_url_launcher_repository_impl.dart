import 'package:flutter/services.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/repository_interface/external_url_launcher_repository.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

typedef ExternalLaunchUrl =
    Future<bool> Function(
      Uri url, {
      required url_launcher.LaunchMode mode,
    });

/// `url_launcher` を使って外部 URL を開く Repository 実装です。
final class ExternalUrlLauncherRepositoryImpl
    implements ExternalUrlLauncherRepository {
  ExternalUrlLauncherRepositoryImpl({ExternalLaunchUrl? launchUrl})
    : _launchUrl = launchUrl ?? url_launcher.launchUrl;

  final ExternalLaunchUrl _launchUrl;

  @override
  Future<void> open(Uri url) async {
    try {
      final didLaunch = await _launchUrl(
        url,
        mode: url_launcher.LaunchMode.externalApplication,
      );
      if (!didLaunch) {
        throw const UnknownDomainException(
          message: 'Failed to launch external URL.',
        );
      }
    } on AppException {
      rethrow;
    } on PlatformException catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        UnknownDomainException(
          message: _resolvePlatformExceptionMessage(exception),
          cause: exception,
          stackTrace: stackTrace,
        ),
        stackTrace,
      );
    } on Exception catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        UnknownDomainException(
          message: 'Failed to launch external URL.',
          cause: exception,
          stackTrace: stackTrace,
        ),
        stackTrace,
      );
    }
  }
}

String _resolvePlatformExceptionMessage(PlatformException exception) {
  final message = exception.message?.trim();
  if (message != null && message.isNotEmpty) {
    return message;
  }

  return exception.toString();
}
