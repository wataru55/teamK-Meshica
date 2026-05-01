from __future__ import annotations

from collections.abc import Mapping
from dataclasses import dataclass

from matching.domain.model.region import RegionId
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class BuddyId:
    value: str

    def __post_init__(self) -> None:
        if not self.value:
            raise ValueError("BuddyId must be non-empty")


@dataclass(frozen=True, slots=True)
class Buddy:
    buddy_id: BuddyId
    user_ids: tuple[UserId, UserId]

    def __post_init__(self) -> None:
        if len(self.user_ids) != 2:
            raise ValueError("Buddy must contain exactly 2 users")

    def resolve_users(self, users: Mapping[UserId, User]) -> list[User] | None:
        resolved: list[User] = []
        for uid in self.user_ids:
            user = users.get(uid)
            if user is None:
                return None
            resolved.append(user)
        return resolved

    def shared_region(self, users: Mapping[UserId, User]) -> RegionId | None:
        """全 member が同じ region に居るならその `RegionId` を返す。"""
        regions: set[RegionId] = set()
        for uid in self.user_ids:
            user = users.get(uid)
            if user is None or user.region_id is None:
                return None
            regions.add(user.region_id)
        if len(regions) != 1:
            return None
        return next(iter(regions))
