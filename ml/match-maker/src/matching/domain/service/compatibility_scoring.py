from datetime import datetime

from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.score import Score
from matching.domain.model.scoring_policy import ScoringPolicy
from matching.domain.service.encounter_freshness import encounter_freshness
from matching.domain.service.same_department_penalty import same_department_penalty
from matching.domain.service.tag_affinity import tag_affinity


class CompatibilityScoringService:
    def __init__(self, policy: ScoringPolicy) -> None:
        self._policy = policy

    def score(
        self,
        a: MatchCandidate,
        b: MatchCandidate,
        as_of: datetime,
    ) -> Score:
        raw = self._raw_score(a, b, as_of)
        normalized = self._normalize(raw)
        return Score(normalized)

    def _raw_score(
        self,
        a: MatchCandidate,
        b: MatchCandidate,
        as_of: datetime,
    ) -> float:
        topic_affinity = tag_affinity(
            a.daily_topic_tag_ids or a.profile_topic_tag_ids,
            b.daily_topic_tag_ids or b.profile_topic_tag_ids,
            self._policy.empty_topic_score,
        )
        dept = same_department_penalty(a.leaf_department_id, b.leaf_department_id)
        encounters = a.encounters_by_peer.get(b.user_id, ())
        freshness = encounter_freshness(encounters, as_of, self._policy)
        return (
            self._policy.topic_weight * topic_affinity
            + self._policy.freshness_weight * freshness
            - self._policy.department_penalty_weight * dept
        )

    def _normalize(self, raw: float) -> float:
        span = self._policy.pair_score_raw_max - self._policy.pair_score_raw_min
        normalized = (raw - self._policy.pair_score_raw_min) / span
        # 浮動小数点誤差で境界を僅かに超える場合は clamp する（Score VO 不変条件を守る）
        if normalized < 0.0:
            return 0.0
        if normalized > 1.0:
            return 1.0
        return normalized
