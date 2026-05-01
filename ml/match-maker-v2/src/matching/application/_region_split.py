from __future__ import annotations

from dataclasses import dataclass
from dataclasses import field

from matching.application._classified_users import ClassifiedUsers
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.region import RegionId
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class RegionSplit:
    users_per_region: dict[RegionId, dict[UserId, User]] = field(default_factory=dict)
    buddies_per_region: dict[RegionId, list[Buddy]] = field(default_factory=dict)
    region_unmatched_buddy_ids: list[BuddyId] = field(default_factory=list)

    @classmethod
    def from_classified(cls, classified: ClassifiedUsers) -> RegionSplit:
        """各 User の `region_id` を見て region 別に振り分ける。"""
        users_per_region: dict[RegionId, dict[UserId, User]] = {}
        buddies_per_region: dict[RegionId, list[Buddy]] = {}
        region_unmatched_buddy_ids: list[BuddyId] = []

        for buddy in classified.valid_buddies:
            region_id = buddy.shared_region(classified.valid_users)
            if region_id is None:
                region_unmatched_buddy_ids.append(buddy.buddy_id)
                continue
            buddies_per_region.setdefault(region_id, []).append(buddy)
            for uid in buddy.user_ids:
                users_per_region.setdefault(region_id, {})[uid] = classified.valid_users[uid]

        for uid in classified.valid_single_user_ids:
            user = classified.valid_users[uid]
            assert user.region_id is not None, "find_in_regions contract: single user must have region_id"
            users_per_region.setdefault(user.region_id, {})[uid] = user

        return cls(
            users_per_region=users_per_region,
            buddies_per_region=buddies_per_region,
            region_unmatched_buddy_ids=region_unmatched_buddy_ids,
        )

    def ordered_region_ids(self) -> list[RegionId]:
        """region をまたぐ grouping 結果を決定的にするため `RegionId.value` 昇順で巡回する。"""
        return sorted(
            set(self.users_per_region) | set(self.buddies_per_region),
            key=lambda r: r.value,
        )
