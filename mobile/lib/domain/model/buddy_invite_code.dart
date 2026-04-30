/// バディ招待コードと利用可能期限を表します。
class BuddyInviteCode {
  const BuddyInviteCode({required this.code, required this.expiresAt});

  /// 招待コードです。
  final String code;

  /// 招待コードの利用可能期限です。
  final DateTime expiresAt;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BuddyInviteCode &&
            code == other.code &&
            expiresAt == other.expiresAt;
  }

  @override
  int get hashCode => Object.hash(code, expiresAt);

  @override
  String toString() {
    return 'BuddyInviteCode(code: $code, expiresAt: $expiresAt)';
  }
}
