from __future__ import annotations

from collections.abc import Mapping
from collections.abc import Sequence
from datetime import datetime
from typing import Protocol
from typing import runtime_checkable

from matching.domain.model.buddy import Buddy
from matching.domain.model.matching_result import MatchingResult
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


@runtime_checkable
class GroupingAlgorithm(Protocol):
    """Group users and buddies into parties and unmatched users/buddies."""

    def group(
        self,
        users: Mapping[UserId, User],
        as_of: datetime,
        buddies: Sequence[Buddy] = (),
    ) -> MatchingResult: ...
