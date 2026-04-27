import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:meshica_mobile_app/data/service/auth_browser_service.dart';
import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';

/// `flutter_web_auth_2` で Cognito Hosted UI を開く browser service です。
final class FlutterWebAuth2AuthBrowserService implements AuthBrowserService {
  const FlutterWebAuth2AuthBrowserService();

  @override
  Future<Uri> authenticate(LoginAuthorizationRequest request) async {
    final callbackUrl = await FlutterWebAuth2.authenticate(
      url: request.authorizationUrl.toString(),
      callbackUrlScheme: request.callbackUrlScheme,
    );

    return Uri.parse(callbackUrl);
  }
}
