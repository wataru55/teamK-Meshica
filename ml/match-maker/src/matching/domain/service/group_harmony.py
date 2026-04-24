from collections.abc import Sequence
from datetime import datetime
from itertools import combinations

from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.score import Score
from matching.domain.service.compatibility_scoring import CompatibilityScoringService


class GroupHarmonyService:
    def __init__(self, compatibility: CompatibilityScoringService) -> None:
        self._compatibility = compatibility

    def calc_harmony(
        self,
        group: Sequence[MatchCandidate],
        as_of: datetime,
    ) -> Score:
        """グループ内の全ペアの相性スコアの平均を返す。人数が2未満なら ``Score(0.0)``。"""
        if len(group) <= 1:
            return Score(0.0)
        pair_scores = [self._compatibility.score(a, b, as_of).value for a, b in combinations(group, 2)]
        return Score(sum(pair_scores) / len(pair_scores))
