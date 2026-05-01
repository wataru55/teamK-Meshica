from __future__ import annotations

from dataclasses import dataclass
from dataclasses import field

from matching.domain.model.buddy import BuddyId
from matching.domain.model.ids import Party
from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class MatchingResult:
    parties: list[Party] = field(default_factory=list)
    unmatched_user_ids: list[UserId] = field(default_factory=list)
    unmatched_buddy_ids: list[BuddyId] = field(default_factory=list)
