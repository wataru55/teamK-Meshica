from __future__ import annotations

from collections.abc import Mapping
from dataclasses import dataclass

from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class Atom:
    user_ids: tuple[UserId, ...]
    representative_location: Location
    buddy_id: BuddyId | None = None

    def __post_init__(self) -> None:
        if not self.user_ids:
            raise ValueError("Atom must contain at least one user_id")
        if self.buddy_id is not None and len(self.user_ids) != 2:
            raise ValueError("buddy Atom must contain exactly 2 user_ids")

    @property
    def people_count(self) -> int:
        return len(self.user_ids)

    @property
    def is_buddy(self) -> bool:
        return self.buddy_id is not None

    @classmethod
    def from_single(cls, user: User) -> Atom:
        if user.location is None:
            raise ValueError(f"User {user.user_id} has NULL location")
        return cls(
            user_ids=(user.user_id,),
            representative_location=user.location,
            buddy_id=None,
        )

    @classmethod
    def from_buddy(cls, buddy: Buddy, users: Mapping[UserId, User]) -> Atom:
        u1, u2 = buddy.user_ids
        loc1 = users[u1].location
        loc2 = users[u2].location
        if loc1 is None or loc2 is None:
            raise ValueError(f"Buddy {buddy.buddy_id} has user with NULL location")
        return cls(
            user_ids=(u1, u2),
            representative_location=Location.average([loc1, loc2]),
            buddy_id=buddy.buddy_id,
        )
