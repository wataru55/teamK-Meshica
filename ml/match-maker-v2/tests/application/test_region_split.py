from __future__ import annotations

from matching.application._classified_users import ClassifiedUsers
from matching.application._region_split import RegionSplit
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.region import RegionId
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId

REGION_TOKYO = RegionId("tokyo")
REGION_OSAKA = RegionId("osaka")


def _user(uid: str, region_id: RegionId | None = None) -> User:
    return User(
        user_id=UserId(uid),
        location=Location(latitude=35.0, longitude=139.0),
        region_id=region_id,
    )


class TestRegionSplitFromClassified:
    def test_singles_split_by_region(self) -> None:
        valid_users = {
            UserId("u1"): _user("u1", REGION_TOKYO),
            UserId("u2"): _user("u2", REGION_OSAKA),
        }
        classified = ClassifiedUsers(
            valid_users=valid_users,
            valid_single_user_ids={UserId("u1"), UserId("u2")},
        )
        split = RegionSplit.from_classified(classified)
        assert UserId("u1") in split.users_per_region[REGION_TOKYO]
        assert UserId("u2") in split.users_per_region[REGION_OSAKA]
        assert split.region_unmatched_buddy_ids == []

    def test_buddy_same_region_placed_together(self) -> None:
        valid_users = {
            UserId("u1"): _user("u1", REGION_TOKYO),
            UserId("u2"): _user("u2", REGION_TOKYO),
        }
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        classified = ClassifiedUsers(
            valid_users=valid_users,
            valid_buddies=[buddy],
        )
        split = RegionSplit.from_classified(classified)
        assert split.buddies_per_region[REGION_TOKYO] == [buddy]
        assert UserId("u1") in split.users_per_region[REGION_TOKYO]
        assert UserId("u2") in split.users_per_region[REGION_TOKYO]

    def test_buddy_different_region_unmatched(self) -> None:
        valid_users = {
            UserId("u1"): _user("u1", REGION_TOKYO),
            UserId("u2"): _user("u2", REGION_OSAKA),
        }
        buddy = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        classified = ClassifiedUsers(
            valid_users=valid_users,
            valid_buddies=[buddy],
        )
        split = RegionSplit.from_classified(classified)
        assert split.region_unmatched_buddy_ids == [BuddyId("b1")]
        assert split.users_per_region == {}
        assert split.buddies_per_region == {}

    def test_ordered_region_ids_is_sorted(self) -> None:
        valid_users = {
            UserId("u1"): _user("u1", RegionId("zzz")),
            UserId("u2"): _user("u2", RegionId("aaa")),
        }
        classified = ClassifiedUsers(
            valid_users=valid_users,
            valid_single_user_ids={UserId("u1"), UserId("u2")},
        )
        split = RegionSplit.from_classified(classified)
        ordered = split.ordered_region_ids()
        assert [r.value for r in ordered] == ["aaa", "zzz"]
