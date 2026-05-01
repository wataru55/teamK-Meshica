from __future__ import annotations

import math
from collections.abc import Sequence
from datetime import datetime

from matching.domain.model.past_encounter import PastEncounter

_DEFAULT_DECAY_DAYS = 90.0
_DEFAULT_WINDOW_DAYS = 365.0
_SECONDS_PER_DAY = 86_400.0


class ExponentialDecayEncounterPolicy:
    """指数減衰で encounter weight を計算する `EncounterPolicy` 実装。

    数式:
        weight = Σ_event exp(- days_ago(event) / decay_days)        (days_ago ≦ window_days)

    挙動:
        - 0 件                    -> 0.0
        - 今日 (d=0) 1 件         -> exp(0) = 1.0
        - decay_days 前に 1 件    -> exp(-1) ≈ 0.368
        - window_days 超過の 1 件 -> 0
        - 複数件は単純加算 (= 共起回数を時間で discount したもの)
    """

    def __init__(
        self,
        decay_days: float = _DEFAULT_DECAY_DAYS,
        window_days: float = _DEFAULT_WINDOW_DAYS,
    ) -> None:
        if decay_days <= 0:
            raise ValueError("decay_days must be > 0")
        if window_days < 0:
            raise ValueError("window_days must be >= 0")
        self._decay_days = decay_days
        self._window_days = window_days

    @property
    def decay_days(self) -> float:
        return self._decay_days

    @property
    def window_days(self) -> float:
        return self._window_days

    def weight(self, encounters: Sequence[PastEncounter], as_of: datetime) -> float:
        if not encounters:
            return 0.0
        total = 0.0
        for event in encounters:
            days_ago = (as_of - event.occurred_at).total_seconds() / _SECONDS_PER_DAY
            if days_ago < 0 or days_ago > self._window_days:
                continue
            total += math.exp(-days_ago / self._decay_days)
        return total
