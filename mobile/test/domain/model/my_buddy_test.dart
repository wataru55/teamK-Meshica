import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

void main() {
  group('正常系', () {
    test('noneはBuddyInfoを持たない', () {
      const myBuddy = MyBuddy.none();

      expect(myBuddy.status, MyBuddyStatus.none);
      expect(myBuddy.buddy, isNull);
      expect(myBuddy.hasBuddy, isFalse);
    });

    test('failedはBuddyInfoを持たない', () {
      const myBuddy = MyBuddy.failed();

      expect(myBuddy.status, MyBuddyStatus.failed);
      expect(myBuddy.buddy, isNull);
      expect(myBuddy.hasBuddy, isFalse);
    });

    test('successだけBuddyInfoを持つ', () {
      const buddy = BuddyInfo(buddyId: 'buddy-1', buddyUserId: 'user-2');
      const myBuddy = MyBuddy.success(buddy: buddy);

      expect(myBuddy.status, MyBuddyStatus.success);
      expect(myBuddy.buddy, buddy);
      expect(myBuddy.hasBuddy, isTrue);
    });

    test('profileがbuddyUserIdと一致するか検証できる', () {
      const buddy = BuddyInfo(
        buddyId: 'buddy-1',
        buddyUserId: 'user-2',
        profile: Profile(
          userId: 'user-2',
          name: 'Buddy User',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: false,
        ),
      );

      expect(buddy.hasValidProfileReference, isTrue);
    });

    test('profileがbuddyUserIdと異なる場合を検出できる', () {
      const buddy = BuddyInfo(
        buddyId: 'buddy-1',
        buddyUserId: 'user-2',
        profile: Profile(
          userId: 'user-3',
          name: 'Other User',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: false,
        ),
      );

      expect(buddy.hasValidProfileReference, isFalse);
    });
  });
}
