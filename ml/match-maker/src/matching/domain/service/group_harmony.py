from collections.abc import Sequence
from datetime import datetime
from itertools import combinations

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.score import Score
from matching.domain.service.compatibility_scoring import CompatibilityScoringService


class GroupHarmonyService:
    def __init__(self, compatibility: CompatibilityScoringService) -> None:
        self._compatibility = compatibility

    def harmony_of(
        self,
        group: Sequence[MatchCandidate],
        as_of: datetime,
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> Score:
        if len(group) <= 1:
            return Score(0.0)

        intra_buddy_pairs = frozenset(frozenset(bg.user_ids) for bg in buddy_groups)

        pair_scores: list[float] = []
        for a, b in combinations(group, 2):
            if frozenset((a.user_id, b.user_id)) in intra_buddy_pairs:
                continue
            pair_scores.append(self._compatibility.score(a, b, as_of).value)

        if not pair_scores:
            return Score(0.0)
        return Score(sum(pair_scores) / len(pair_scores))
