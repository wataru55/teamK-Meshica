abstract final class AppRoutePaths {
  static const authGate = '/auth-gate';
  static const login = '/login';
  static const history = '/history';
  static const home = '/home';
  static const profile = '/profile';

  static const matchmakingSegment = 'matchmaking';
  static const matchmaking = '$home/$matchmakingSegment';

  static const chat = '/chat';

  static const profileEditSegment = 'edit';

  static String groupChat(String groupId) {
    return '$chat/${Uri.encodeComponent(groupId)}';
  }

  static String userProfile(String userId) {
    return '$profile/${Uri.encodeComponent(userId)}';
  }
}
