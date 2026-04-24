from collections.abc import Mapping
from datetime import datetime
from typing import Protocol

from matching.domain.model.ids import Party
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate


class GroupingAlgorithm(Protocol):
    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,
    ) -> tuple[list[Party], list[UserId]]: ...
