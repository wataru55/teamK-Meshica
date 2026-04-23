from datetime import UTC
from datetime import datetime

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.ids import BuddyId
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
    assert _service().harmony_of([], _AS_OF) == Score(0.0)


def test_single_member_returns_zero() -> None:
    assert _service().harmony_of([_candidate("a")], _AS_OF) == Score(0.0)


def test_pair_equals_pair_score() -> None:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    a = _candidate("a", dept="d-1", tags={"t1"})
    b = _candidate("b", dept="d-2", tags={"t1"})
    assert harmony.harmony_of([a, b], _AS_OF).value == compatibility.score(a, b, _AS_OF).value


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
    assert harmony.harmony_of([a, b, c], _AS_OF).value == expected_avg


def test_returns_score_vo() -> None:
    h = _service().harmony_of([_candidate("a"), _candidate("b")], _AS_OF)
    assert isinstance(h, Score)


def test_buddy_groups_default_is_backward_compatible() -> None:
    """buddy_groups 省略時 / 空時に挙動が従来と完全一致することを保証する (回帰)。"""
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    a = _candidate("a", dept="d-1", tags={"t1"})
    b = _candidate("b", dept="d-2", tags={"t1", "t2"})
    c = _candidate("c", dept="d-3", tags={"t2"})
    implicit = harmony.harmony_of([a, b, c], _AS_OF).value
    explicit = harmony.harmony_of([a, b, c], _AS_OF, buddy_groups=()).value
    assert implicit == explicit


def test_intra_buddy_pair_is_excluded_from_harmony() -> None:
    """buddy (A, B) を含む group では (A, B) pair が harmony 平均から除外される。"""
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    # buddy 内 pair が同部署でも同タグでも encounter でも、harmony に混ざらないことを示す。
    a = _candidate("a", dept="d-1", tags={"t-shared"})
    b = _candidate("b", dept="d-1", tags={"t-shared"})
    c = _candidate("c", dept="d-2", tags={"t-other"})
    d = _candidate("d", dept="d-3", tags={"t-other"})
    buddy = BuddyGroup(buddy_id=BuddyId("bg-1"), user_ids=(UserId("a"), UserId("b")))
    # 期待値: (a,c), (a,d), (b,c), (b,d), (c,d) の 5 pair 平均 ((a,b) は除外)
    expected_pairs = [
        compatibility.score(a, c, _AS_OF).value,
        compatibility.score(a, d, _AS_OF).value,
        compatibility.score(b, c, _AS_OF).value,
        compatibility.score(b, d, _AS_OF).value,
        compatibility.score(c, d, _AS_OF).value,
    ]
    expected = sum(expected_pairs) / len(expected_pairs)
    actual = harmony.harmony_of([a, b, c, d], _AS_OF, buddy_groups=[buddy]).value
    assert actual == expected


def test_harmony_ignores_buddy_groups_outside_the_party() -> None:
    """party に含まれない buddy 定義は harmony に影響しない。"""
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    a = _candidate("a", dept="d-1", tags={"t1"})
    b = _candidate("b", dept="d-2", tags={"t1"})
    # buddy は party に 1 人しかいないので intra pair は存在しない
    foreign_buddy = BuddyGroup(buddy_id=BuddyId("bg-x"), user_ids=(UserId("a"), UserId("z")))
    implicit = harmony.harmony_of([a, b], _AS_OF).value
    with_foreign = harmony.harmony_of([a, b], _AS_OF, buddy_groups=[foreign_buddy]).value
    assert implicit == with_foreign


def test_buddy_only_pair_returns_zero() -> None:
    """group が buddy 1 組 (= 2 人) だけで、pair が全て intra-buddy なら 0 を返す。"""
    harmony = _service()
    a = _candidate("a", dept="d-1", tags={"t1"})
    b = _candidate("b", dept="d-1", tags={"t1"})
    buddy = BuddyGroup(buddy_id=BuddyId("bg-1"), user_ids=(UserId("a"), UserId("b")))
    assert harmony.harmony_of([a, b], _AS_OF, buddy_groups=[buddy]) == Score(0.0)
