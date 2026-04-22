import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

extension ProfileUIEx on Profile {
  String get formattedBio {
    final resolvedBio = bio?.trim();
    if (resolvedBio == null || resolvedBio.isEmpty) {
      return t.profile.bioPlaceholder;
    }

    return resolvedBio;
  }

  String get formattedUserId => '@$userId';
}
