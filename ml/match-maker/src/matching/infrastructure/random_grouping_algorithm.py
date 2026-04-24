import random
from collections.abc import Mapping
from datetime import datetime

from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.ids import Party
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate

TARGET_SIZE = 4


class RandomGroupingAlgorithm:
    def __init__(
        self,
        target_size: int = TARGET_SIZE,
        min_size: int = MIN_SIZE,
    ) -> None:
        self._target_size = target_size
        self._min_size = min_size

    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,  # noqa: ARG002
    ) -> tuple[list[Party], list[UserId]]:
        user_ids = list(candidates.keys())
        if len(user_ids) == 0:
            return [], []

        if len(user_ids) < self._min_size:
            return [], user_ids

        shuffled = list(user_ids)
        random.shuffle(shuffled)

        num_groups = len(shuffled) // self._target_size
        remainder = len(shuffled) - num_groups * self._target_size

        if remainder >= self._min_size:
            num_groups += 1

        base_size = len(shuffled) // num_groups
        extra = len(shuffled) % num_groups

        parties: list[Party] = []
        idx = 0
        for i in range(num_groups):
            size = base_size + (1 if i < extra else 0)
            parties.append(Party.from_user_ids(shuffled[idx : idx + size]))
            idx += size

        return parties, []
