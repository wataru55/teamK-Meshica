import 'package:meshica_mobile_app/domain/repository_interface/external_url_launcher_repository.dart';

/// 外部 URL を端末の標準アプリで開く use case です。
final class OpenExternalUrlUseCase {
  const OpenExternalUrlUseCase(this._repository);

  final ExternalUrlLauncherRepository _repository;

  /// [url] を外部ブラウザまたは対応アプリで開きます。
  Future<void> execute(Uri url) {
    return _repository.open(url);
  }
}
