from __future__ import annotations

import math
from datetime import UTC
from datetime import datetime
from datetime import timedelta

import pytest

from matching.domain.model.past_encounter import PastEncounter
from matching.domain.model.user_id import UserId
from matching.infrastructure.policy.exponential_decay_encounter_policy import ExponentialDecayEncounterPolicy

_AS_OF = datetime(2026, 4, 29, 12, 0, 0, tzinfo=UTC)
_PEER = UserId("peer")


def _encounter(days_ago: float) -> PastEncounter:
    return PastEncounter(peer=_PEER, occurred_at=_AS_OF - timedelta(days=days_ago))


class TestExponentialDecayEncounterPolicy:
    def test_zero_encounters_returns_zero(self) -> None:
        policy = ExponentialDecayEncounterPolicy()
        assert policy.weight([], _AS_OF) == 0.0

    def test_today_one_encounter_returns_one(self) -> None:
        policy = ExponentialDecayEncounterPolicy()
        assert policy.weight([_encounter(0)], _AS_OF) == pytest.approx(1.0)

    def test_decay_days_ago_returns_inverse_e(self) -> None:
        policy = ExponentialDecayEncounterPolicy(decay_days=90.0, window_days=365.0)
        assert policy.weight([_encounter(90)], _AS_OF) == pytest.approx(1.0 / math.e, rel=1e-6)

    def test_window_exceeded_is_ignored(self) -> None:
        policy = ExponentialDecayEncounterPolicy(decay_days=90.0, window_days=365.0)
        assert policy.weight([_encounter(366)], _AS_OF) == 0.0

    def test_negative_days_ago_is_ignored(self) -> None:
        future = PastEncounter(peer=_PEER, occurred_at=_AS_OF + timedelta(days=1))
        policy = ExponentialDecayEncounterPolicy()
        assert policy.weight([future], _AS_OF) == 0.0

    def test_multiple_encounters_are_summed(self) -> None:
        policy = ExponentialDecayEncounterPolicy(decay_days=90.0, window_days=365.0)
        encounters = [_encounter(0), _encounter(30), _encounter(90), _encounter(200)]
        expected = math.exp(0.0) + math.exp(-30 / 90) + math.exp(-1.0) + math.exp(-200 / 90)
        assert policy.weight(encounters, _AS_OF) == pytest.approx(expected, rel=1e-6)

    def test_invalid_decay_days_raises(self) -> None:
        with pytest.raises(ValueError, match="decay_days"):
            ExponentialDecayEncounterPolicy(decay_days=0.0)
        with pytest.raises(ValueError, match="decay_days"):
            ExponentialDecayEncounterPolicy(decay_days=-1.0)

    def test_invalid_window_days_raises(self) -> None:
        with pytest.raises(ValueError, match="window_days"):
            ExponentialDecayEncounterPolicy(window_days=-1.0)
