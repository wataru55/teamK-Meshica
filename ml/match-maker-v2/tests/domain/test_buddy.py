from __future__ import annotations

import pytest

from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.region import RegionId
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId

REGION_TOKYO = RegionId("tokyo")
REGION_OSAKA = RegionId("osaka")


def _user(uid: str, *, region_id: RegionId | None = REGION_TOKYO) -> User:
    return User(
        user_id=UserId(uid),
        location=Location(latitude=35.0, longitude=139.0),
        region_id=region_id,
    )


class TestBuddyConstruction:
    def test_buddy_id_must_be_non_empty(self) -> None:
        with pytest.raises(ValueError):
            BuddyId("")

    def test_buddy_must_have_two_members(self) -> None:
        with pytest.raises(ValueError, match="exactly 2"):
            Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"),))  # type: ignore[arg-type]


class TestResolveUsers:
    def test_returns_users_when_all_valid(self) -> None:
        u1, u2 = _user("u1"), _user("u2")
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        resolved = buddy.resolve_users({UserId("u1"): u1, UserId("u2"): u2})
        assert resolved == [u1, u2]

    def test_returns_none_when_member_missing(self) -> None:
        u1 = _user("u1")
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        assert buddy.resolve_users({UserId("u1"): u1}) is None


class TestSharedRegion:
    def test_returns_region_when_all_in_same_region(self) -> None:
        u1 = _user("u1", region_id=REGION_TOKYO)
        u2 = _user("u2", region_id=REGION_TOKYO)
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        assert buddy.shared_region({UserId("u1"): u1, UserId("u2"): u2}) == REGION_TOKYO

    def test_returns_none_when_members_in_different_regions(self) -> None:
        u1 = _user("u1", region_id=REGION_TOKYO)
        u2 = _user("u2", region_id=REGION_OSAKA)
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        assert buddy.shared_region({UserId("u1"): u1, UserId("u2"): u2}) is None

    def test_returns_none_when_member_has_no_region(self) -> None:
        u1 = _user("u1", region_id=REGION_TOKYO)
        u2 = _user("u2", region_id=None)
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        assert buddy.shared_region({UserId("u1"): u1, UserId("u2"): u2}) is None

    def test_returns_none_when_member_missing(self) -> None:
        u1 = _user("u1", region_id=REGION_TOKYO)
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        assert buddy.shared_region({UserId("u1"): u1}) is None
