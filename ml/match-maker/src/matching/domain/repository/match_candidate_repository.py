from collections.abc import Mapping
from collections.abc import Sequence
from datetime import datetime
from typing import Protocol

from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate


class MatchCandidateRepository(Protocol):
    def get_candidates(
        self,
        user_ids: Sequence[UserId],
        as_of: datetime,
    ) -> Mapping[UserId, MatchCandidate]: ...
