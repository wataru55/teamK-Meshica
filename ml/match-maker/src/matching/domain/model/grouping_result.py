from collections.abc import Iterator
from dataclasses import dataclass

from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import UserId


@dataclass(frozen=True, slots=True)
class GroupingResult:
    parties: list[list[UserId]]
    unmatched_user_ids: list[UserId]
    unmatched_buddy_ids: list[BuddyId]

    def __iter__(self) -> Iterator[list[list[UserId]] | list[UserId]]:
        yield self.parties
        yield self.unmatched_user_ids
