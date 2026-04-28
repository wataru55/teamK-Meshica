import logging
from collections.abc import Mapping
from collections.abc import Sequence
from datetime import UTC
from datetime import datetime

import pytest

from matching.application.create_matches_use_case import CreateMatchesUseCase
from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import Party
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.compatibility_scoring import CompatibilityScoringService
from matching.domain.service.group_harmony import GroupHarmonyService

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


class _FakeRepository:
    def __init__(self, data: Mapping[UserId, MatchCandidate]) -> None:
        self._data = data

    def get_candidates(
        self,
        user_ids: Sequence[UserId],
        as_of: datetime,  # noqa: ARG002
    ) -> Mapping[UserId, MatchCandidate]:
        return {uid: self._data[uid] for uid in user_ids if uid in self._data}


class _FakeGrouping:
    def __init__(
        self,
        parties: list[Party] | None = None,
        unmatched: list[UserId] | None = None,
        unmatched_buddy_ids: list[BuddyId] | None = None,
    ) -> None:
        self._parties = parties or []
        self._unmatched = unmatched or []
        self._unmatched_buddy_ids = unmatched_buddy_ids or []
        self.received: list[UserId] | None = None
        self.received_as_of: datetime | None = None
        self.received_buddy_groups: list[BuddyGroup] | None = None

    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> GroupingResult:
        self.received = list(candidates.keys())
        self.received_as_of = as_of
        self.received_buddy_groups = list(buddy_groups)
        return GroupingResult(self._parties, self._unmatched, self._unmatched_buddy_ids)


def _valid(uid: str) -> MatchCandidate:
    return MatchCandidate(user_id=UserId(uid), leaf_department_id=DepartmentId("d-1"))


def _invalid(uid: str) -> MatchCandidate:
    return MatchCandidate(user_id=UserId(uid), leaf_department_id=None)


def _make_use_case(
    repository: _FakeRepository,
    grouping: _FakeGrouping,
    algorithm_name: str = "test-algo",
) -> CreateMatchesUseCase:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    return CreateMatchesUseCase(
        repository=repository,
        grouping=grouping,
        harmony=harmony,
        algorithm_name=algorithm_name,
    )


def test_invalid_candidates_go_to_unmatched() -> None:
    u1, u2, u3 = UserId("u1"), UserId("u2"), UserId("u3")
    repo = _FakeRepository({u1: _valid("u1"), u2: _invalid("u2"), u3: _valid("u3")})
    grouping = _FakeGrouping(parties=[Party.from_user_ids([u1, u3])])
    use_case = _make_use_case(repo, grouping)

    result = use_case.execute([u1, u2, u3], _AS_OF)

    assert result.parties == [Party.from_user_ids([u1, u3])]
    assert result.unmatched_user_ids == [u2]
    assert result.unmatched_buddy_ids == []
    assert grouping.received == [u1, u3]
    assert grouping.received_as_of == _AS_OF


def test_missing_from_repository_goes_to_unmatched() -> None:
    u1, u2 = UserId("u1"), UserId("u2")
    repo = _FakeRepository({u1: _valid("u1")})
    grouping = _FakeGrouping(parties=[], unmatched=[u1])
    use_case = _make_use_case(repo, grouping)

    result = use_case.execute([u1, u2], _AS_OF)

    assert result.parties == []
    assert set(result.unmatched_user_ids) == {u1, u2}
    assert result.unmatched_buddy_ids == []


def test_grouping_unmatched_appended_to_final_unmatched() -> None:
    u1, u2, u3 = UserId("u1"), UserId("u2"), UserId("u3")
    repo = _FakeRepository({u1: _valid("u1"), u2: _valid("u2"), u3: _valid("u3")})
    grouping = _FakeGrouping(parties=[], unmatched=[u1, u2, u3])
    use_case = _make_use_case(repo, grouping)

    result = use_case.execute([u1, u2, u3], _AS_OF)

    assert result.parties == []
    assert set(result.unmatched_user_ids) == {u1, u2, u3}
    assert result.unmatched_buddy_ids == []


def test_empty_input_returns_empty() -> None:
    repo = _FakeRepository({})
    grouping = _FakeGrouping()
    use_case = _make_use_case(repo, grouping)

    result = use_case.execute([], _AS_OF)

    assert result.parties == []
    assert result.unmatched_user_ids == []
    assert result.unmatched_buddy_ids == []
    assert grouping.received == []


def test_invalid_buddy_goes_to_unmatched_buddy_ids() -> None:
    u1, u2, u3 = UserId("u1"), UserId("u2"), UserId("u3")
    buddy_group = BuddyGroup(BuddyId("b1"), (u2, u3))
    repo = _FakeRepository({u1: _valid("u1"), u2: _valid("u2"), u3: _invalid("u3")})
    grouping = _FakeGrouping(parties=[[u1]])
    use_case = _make_use_case(repo, grouping)

    result = use_case.execute([u1], _AS_OF, [buddy_group])

    assert result.parties == [[u1]]
    assert result.unmatched_user_ids == []
    assert result.unmatched_buddy_ids == [BuddyId("b1")]
    assert grouping.received == [u1]
    assert grouping.received_buddy_groups == []


class TestObservabilityLogs:
    """observability log 実装の検証。"""

    _USE_CASE_LOGGER = "matching.application.create_matches_use_case"

    def _extras(self, caplog: pytest.LogCaptureFixture, event: str) -> list[logging.LogRecord]:
        return [r for r in caplog.records if r.name == self._USE_CASE_LOGGER and getattr(r, "event", None) == event]

    def test_party_created_emits_one_log_per_party(self, caplog: pytest.LogCaptureFixture) -> None:
        u1, u2, u3, u4, u5, u6 = (UserId(f"u{i}") for i in range(1, 7))
        repo = _FakeRepository({u: _valid(u.value) for u in [u1, u2, u3, u4, u5, u6]})
        grouping = _FakeGrouping(
            parties=[Party.from_user_ids([u1, u2, u3]), Party.from_user_ids([u4, u5, u6])],
        )
        use_case = _make_use_case(repo, grouping, algorithm_name="greedy")

        with caplog.at_level(logging.INFO, logger=self._USE_CASE_LOGGER):
            use_case.execute([u1, u2, u3, u4, u5, u6], _AS_OF)

        party_records = self._extras(caplog, "party_created")
        assert len(party_records) == 2
        for rec in party_records:
            assert rec.algorithm == "greedy"
            assert rec.party_size == 3
            assert 0.0 <= rec.harmony <= 1.0

    def test_matching_completed_emits_summary_once(self, caplog: pytest.LogCaptureFixture) -> None:
        u1, u2, u3 = UserId("u1"), UserId("u2"), UserId("u3")
        repo = _FakeRepository({u1: _valid("u1"), u2: _invalid("u2"), u3: _valid("u3")})
        grouping = _FakeGrouping(parties=[Party.from_user_ids([u1, u3])])
        use_case = _make_use_case(repo, grouping, algorithm_name="random")

        with caplog.at_level(logging.INFO, logger=self._USE_CASE_LOGGER):
            use_case.execute([u1, u2, u3], _AS_OF)

        summary = self._extras(caplog, "matching_completed")
        assert len(summary) == 1
        rec = summary[0]
        assert rec.algorithm == "random"
        assert rec.num_parties == 1
        assert rec.num_matched == 2
        assert rec.num_unmatched == 1
        assert rec.num_invalid_candidate == 1
        assert rec.num_grouping_leftover == 0

    def test_empty_input_still_logs_summary(self, caplog: pytest.LogCaptureFixture) -> None:
        repo = _FakeRepository({})
        grouping = _FakeGrouping()
        use_case = _make_use_case(repo, grouping, algorithm_name="random")

        with caplog.at_level(logging.INFO, logger=self._USE_CASE_LOGGER):
            use_case.execute([], _AS_OF)

        assert self._extras(caplog, "party_created") == []
        summary = self._extras(caplog, "matching_completed")
        assert len(summary) == 1
        assert summary[0].num_parties == 0
        assert summary[0].num_matched == 0
        assert summary[0].num_unmatched == 0

    def test_algorithm_name_default_is_unknown(self, caplog: pytest.LogCaptureFixture) -> None:
        """`algorithm_name` を渡さずに構築した場合は 'unknown' になる（後方互換）。"""
        compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
        harmony = GroupHarmonyService(compatibility)
        u1, u2, u3 = UserId("u1"), UserId("u2"), UserId("u3")
        use_case = CreateMatchesUseCase(
            repository=_FakeRepository({u1: _valid("u1"), u2: _valid("u2"), u3: _valid("u3")}),
            grouping=_FakeGrouping(parties=[Party.from_user_ids([u1, u2, u3])]),
            harmony=harmony,
        )

        with caplog.at_level(logging.INFO, logger=self._USE_CASE_LOGGER):
            use_case.execute([u1, u2, u3], _AS_OF)

        records = self._extras(caplog, "party_created")
        assert records and records[0].algorithm == "unknown"
