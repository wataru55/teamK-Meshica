import 'package:meshica_mobile_app/domain/model/profile.dart';

const _profileBioPlaceholder = '自己紹介はまだ設定されていません。';

extension ProfileUIEx on Profile {
  String get formattedBio {
    final resolvedBio = bio?.trim();
    if (resolvedBio == null || resolvedBio.isEmpty) {
      return _profileBioPlaceholder;
    }

    return resolvedBio;
  }

  String get formattedUserId => '@$userId';
}
