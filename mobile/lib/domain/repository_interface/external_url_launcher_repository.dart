/// 外部 URL を端末の標準アプリで開く domain 契約です。
abstract interface class ExternalUrlLauncherRepository {
  /// [url] を外部ブラウザまたは対応アプリで開きます。
  Future<void> open(Uri url);
}
