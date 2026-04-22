from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class ScoringPolicy:
    topic_weight: float = 0.30
    freshness_weight: float = 0.40
    department_penalty_weight: float = 0.55
    encounter_decay_days: float = 90.0
    encounter_window_days: float = 365.0
    empty_topic_score: float = 0.0

    @property
    def pair_score_raw_min(self) -> float:
        return -self.department_penalty_weight

    @property
    def pair_score_raw_max(self) -> float:
        return self.topic_weight + self.freshness_weight


DEFAULT_SCORING_POLICY = ScoringPolicy()
