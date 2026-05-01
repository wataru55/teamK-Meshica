from __future__ import annotations

from datetime import UTC
from datetime import datetime

import pytest

from matching.domain.model.past_encounter import PastEncounter
from matching.domain.model.user_id import UserId


class TestPastEncounter:
    def test_creates_with_tz_aware_datetime(self) -> None:
        encounter = PastEncounter(
            peer=UserId("u1"),
            occurred_at=datetime(2026, 1, 1, tzinfo=UTC),
        )
        assert encounter.peer == UserId("u1")

    def test_rejects_naive_datetime(self) -> None:
        with pytest.raises(ValueError, match="tz-aware"):
            PastEncounter(peer=UserId("u1"), occurred_at=datetime(2026, 1, 1))

    def test_is_frozen(self) -> None:
        encounter = PastEncounter(peer=UserId("u1"), occurred_at=datetime(2026, 1, 1, tzinfo=UTC))
        with pytest.raises((AttributeError, TypeError)):
            encounter.peer = UserId("u2")  # type: ignore[misc]
