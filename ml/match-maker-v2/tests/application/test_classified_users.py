from __future__ import annotations

from matching.application._classified_users import ClassifiedUsers
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


def _user(uid: str) -> User:
    return User(user_id=UserId(uid), location=Location(latitude=0, longitude=0))


class TestClassifiedUsersBuild:
    def test_valid_singles_only(self) -> None:
        users = {UserId("u1"): _user("u1"), UserId("u2"): _user("u2")}
        classified = ClassifiedUsers.build([UserId("u1"), UserId("u2")], [], users)
        assert classified.valid_single_user_ids == {UserId("u1"), UserId("u2")}
        assert classified.invalid_user_ids == []

    def test_user_absent_from_repository_is_invalid(self) -> None:
        """`find_in_regions` contract で除外された user は users に居ないため invalid_user_ids へ."""
        users = {UserId("u2"): _user("u2")}
        classified = ClassifiedUsers.build([UserId("u1"), UserId("u2")], [], users)
        assert classified.invalid_user_ids == [UserId("u1")]
        assert classified.valid_single_user_ids == {UserId("u2")}

    def test_buddy_with_missing_member_is_dropped(self) -> None:
        """member が users に居ない (= contract で除外された) buddy は invalid 扱い."""
        users = {UserId("u2"): _user("u2")}
        buddies = [Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))]
        classified = ClassifiedUsers.build([], buddies, users)
        assert classified.valid_buddies == []
        assert classified.invalid_buddy_ids == [BuddyId("b1")]
        assert classified.valid_single_user_ids == set()

    def test_valid_buddy_includes_members_in_valid_users(self) -> None:
        users = {UserId("u1"): _user("u1"), UserId("u2"): _user("u2")}
        buddies = [Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))]
        classified = ClassifiedUsers.build([], buddies, users)
        assert classified.valid_buddies == buddies
        assert UserId("u1") in classified.valid_users
        assert UserId("u2") in classified.valid_users
        assert classified.valid_single_user_ids == set()
