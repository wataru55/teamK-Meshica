from collections.abc import Mapping
from collections.abc import Sequence
from datetime import datetime
from typing import Protocol

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate


class GroupingAlgorithm(Protocol):
    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> GroupingResult: ...
