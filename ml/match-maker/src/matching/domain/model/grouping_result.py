from collections.abc import Iterator
from dataclasses import dataclass

from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import Party
from matching.domain.model.ids import UserId


@dataclass(frozen=True, slots=True)
class GroupingResult:
    parties: list[Party]
    unmatched_user_ids: list[UserId]
    unmatched_buddy_ids: list[BuddyId]

    def __iter__(self) -> Iterator[list[Party] | list[UserId] | list[BuddyId]]:
        yield self.parties
        yield self.unmatched_user_ids
        yield self.unmatched_buddy_ids
