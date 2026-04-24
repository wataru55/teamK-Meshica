from datetime import UTC
from datetime import datetime

from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.score import Score
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.compatibility_scoring import CompatibilityScoringService
from matching.domain.service.group_harmony import GroupHarmonyService

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


def _candidate(uid: str, dept: str = "d-1", tags: set[str] | None = None) -> MatchCandidate:
    return MatchCandidate(
        user_id=UserId(uid),
        leaf_department_id=DepartmentId(dept),
        daily_topic_tag_ids=frozenset(TagId(t) for t in (tags or set())),
    )


def _service() -> GroupHarmonyService:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    return GroupHarmonyService(compatibility)


def test_empty_group_returns_zero() -> None:
    assert _service().calc_harmony([], _AS_OF) == Score(0.0)


def test_single_member_returns_zero() -> None:
    assert _service().calc_harmony([_candidate("a")], _AS_OF) == Score(0.0)


def test_pair_equals_pair_score() -> None:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    a = _candidate("a", dept="d-1", tags={"t1"})
    b = _candidate("b", dept="d-2", tags={"t1"})
    assert harmony.calc_harmony([a, b], _AS_OF).value == compatibility.score(a, b, _AS_OF).value


def test_triple_averages_pair_scores() -> None:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    a = _candidate("a", dept="d-1", tags={"t1"})
    b = _candidate("b", dept="d-2", tags={"t1"})
    c = _candidate("c", dept="d-3", tags={"t1"})
    expected_avg = (
        compatibility.score(a, b, _AS_OF).value
        + compatibility.score(a, c, _AS_OF).value
        + compatibility.score(b, c, _AS_OF).value
    ) / 3
    assert harmony.calc_harmony([a, b, c], _AS_OF).value == expected_avg


def test_returns_score_vo() -> None:
    h = _service().calc_harmony([_candidate("a"), _candidate("b")], _AS_OF)
    assert isinstance(h, Score)
