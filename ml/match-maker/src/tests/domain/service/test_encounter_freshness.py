from datetime import UTC
from datetime import datetime
from datetime import timedelta

import pytest

from matching.domain.model.ids import UserId
from matching.domain.model.past_encounter import PastEncounter
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.encounter_freshness import encounter_freshness

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


def _event(days_ago: float, party_id: str = "p-1") -> PastEncounter:
    return PastEncounter(
        peer=UserId("peer"),
        party_id=party_id,
        occurred_at=_AS_OF - timedelta(days=days_ago),
    )


def test_no_encounters_returns_one() -> None:
    assert encounter_freshness([], _AS_OF, DEFAULT_SCORING_POLICY) == 1.0


def test_recent_one_decreases_freshness() -> None:
    value = encounter_freshness([_event(1)], _AS_OF, DEFAULT_SCORING_POLICY)
    assert 0.0 < value < 1.0
    # 1 日経過: encounter_count ~= exp(-1/90) ~= 0.989, freshness = 1/(1+0.989) ~= 0.5028
    assert value == pytest.approx(0.5028, abs=1e-3)


def test_old_encounter_beyond_window_ignored() -> None:
    # 365 日超は集計対象外 → freshness = 1.0
    assert encounter_freshness([_event(400)], _AS_OF, DEFAULT_SCORING_POLICY) == 1.0


def test_mix_of_recent_and_expired() -> None:
    only_recent = encounter_freshness([_event(1)], _AS_OF, DEFAULT_SCORING_POLICY)
    mixed = encounter_freshness([_event(1), _event(400)], _AS_OF, DEFAULT_SCORING_POLICY)
    assert only_recent == mixed


def test_future_event_ignored() -> None:
    future = PastEncounter(
        peer=UserId("peer"),
        party_id="p-future",
        occurred_at=_AS_OF + timedelta(days=1),
    )
    assert encounter_freshness([future], _AS_OF, DEFAULT_SCORING_POLICY) == 1.0


def test_same_day_multiple_events_sum() -> None:
    single = encounter_freshness([_event(0, "p-a")], _AS_OF, DEFAULT_SCORING_POLICY)
    double = encounter_freshness([_event(0, "p-a"), _event(0, "p-b")], _AS_OF, DEFAULT_SCORING_POLICY)
    assert double < single


def test_monotonic_decay_older_is_fresher() -> None:
    recent = encounter_freshness([_event(1)], _AS_OF, DEFAULT_SCORING_POLICY)
    old = encounter_freshness([_event(180)], _AS_OF, DEFAULT_SCORING_POLICY)
    assert recent < old
