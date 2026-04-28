from dataclasses import dataclass

from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import UserId


@dataclass(frozen=True, slots=True)
class BuddyGroup:
    buddy_id: BuddyId
    user_ids: tuple[UserId, UserId]

    def __post_init__(self) -> None:
        if len(self.user_ids) != 2:
            raise ValueError("BuddyGroup must contain exactly 2 users")
