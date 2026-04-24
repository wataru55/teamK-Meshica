from datetime import datetime

from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.score import Score
from matching.domain.model.scoring_policy import ScoringPolicy
from matching.domain.service.encounter_freshness import encounter_freshness
from matching.domain.service.same_department_penalty import same_department_penalty
from matching.domain.service.tag_affinity import tag_affinity


class CompatibilityScoringService:
    """2 人の候補者の相性スコアを ``[0.0, 1.0]`` に正規化して返すドメインサービス。

    ``ScoringPolicy`` の重み（トピック一致・出会い鮮度・同部署ペナルティなど）に基づいて
    raw スコアを合成し、``[pair_score_raw_min, pair_score_raw_max]`` で線形正規化する。
    """

    def __init__(self, policy: ScoringPolicy) -> None:
        self._policy = policy

    def score(
        self,
        candidate_a: MatchCandidate,
        candidate_b: MatchCandidate,
        as_of: datetime,
    ) -> Score:
        """候補ペアの正規化済みスコア（``Score``）を返す。"""
        raw = self._raw_score(candidate_a, candidate_b, as_of)
        normalized = self._normalize(raw)
        return Score(normalized)

    def _raw_score(
        self,
        candidate_a: MatchCandidate,
        candidate_b: MatchCandidate,
        as_of: datetime,
    ) -> float:
        """重み付き合成前の raw スコアを返す。正規化前なので範囲は ``[raw_min, raw_max]``。"""
        topic_affinity = tag_affinity(
            candidate_a.daily_topic_tag_ids or candidate_a.profile_topic_tag_ids,
            candidate_b.daily_topic_tag_ids or candidate_b.profile_topic_tag_ids,
            self._policy.empty_topic_score,
        )
        dept = same_department_penalty(candidate_a.leaf_department_id, candidate_b.leaf_department_id)
        encounters = candidate_a.encounters_by_peer.get(candidate_b.user_id, ())
        freshness = encounter_freshness(encounters, as_of, self._policy)
        return (
            self._policy.topic_weight * topic_affinity
            + self._policy.freshness_weight * freshness
            - self._policy.department_penalty_weight * dept
        )

    def _normalize(self, raw: float) -> float:
        """raw スコアを ``[0.0, 1.0]`` にクランプしつつ線形正規化する。"""
        span = self._policy.pair_score_raw_max - self._policy.pair_score_raw_min
        normalized = (raw - self._policy.pair_score_raw_min) / span
        # 浮動小数点誤差で境界を僅かに超える場合は clamp する（Score VO 不変条件を守る）
        if normalized < 0.0:
            return 0.0
        if normalized > 1.0:
            return 1.0
        return normalized
