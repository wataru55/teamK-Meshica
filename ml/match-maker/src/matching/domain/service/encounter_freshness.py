from collections.abc import Iterable
from datetime import datetime
from math import exp

from matching.domain.model.past_encounter import PastEncounter
from matching.domain.model.scoring_policy import ScoringPolicy

_SECONDS_PER_DAY = 86400.0


def _encounter_count(
    encounters: Iterable[PastEncounter],
    as_of: datetime,
    policy: ScoringPolicy,
) -> float:
    total = 0.0
    for event in encounters:
        days_ago = (as_of - event.occurred_at).total_seconds() / _SECONDS_PER_DAY
        if days_ago < 0:
            continue
        if days_ago > policy.encounter_window_days:
            continue
        total += exp(-days_ago / policy.encounter_decay_days)
    return total


def encounter_freshness(
    encounters: Iterable[PastEncounter],
    as_of: datetime,
    policy: ScoringPolicy,
) -> float:
    """過去同席の「新鮮さ」を (0, 1] で返す。最近多く会っているほど 0 に近い。

    例 (decay=90 日, window=365 日):
        encounters 無し         -> count=0,             freshness = 1/(1+0)    = 1.00
        今日 1 回 (d=0)         -> count=e^0 = 1.00,    freshness = 1/(1+1.00) = 0.50
        90 日前 1 回 (d=τ)      -> count=e^-1 ≈ 0.37,   freshness ≈ 1/1.37     ≈ 0.73
        今日 + 90 日前 1 回ずつ -> count ≈ 1.37,        freshness ≈ 1/2.37     ≈ 0.42
        400 日前 1 回 (window外)-> count=0,             freshness              = 1.00
    """
    return 1.0 / (1.0 + _encounter_count(encounters, as_of, policy))
