from datetime import UTC
from datetime import datetime
from datetime import timedelta

from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.past_encounter import PastEncounter
from matching.domain.model.score import Score
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.compatibility_scoring import CompatibilityScoringService

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


def _candidate(
    uid: str,
    *,
    dept: str | None = "d-1",
    daily: set[str] | None = None,
    profile: set[str] | None = None,
    encounters: dict[str, list[datetime]] | None = None,
) -> MatchCandidate:
    encounters_by_peer: dict[UserId, tuple[PastEncounter, ...]] = {}
    for peer_uid, timestamps in (encounters or {}).items():
        peer = UserId(peer_uid)
        encounters_by_peer[peer] = tuple(
            PastEncounter(peer=peer, party_id=f"p-{i}", occurred_at=ts) for i, ts in enumerate(timestamps)
        )
    return MatchCandidate(
        user_id=UserId(uid),
        leaf_department_id=DepartmentId(dept) if dept else None,
        daily_topic_tag_ids=frozenset(TagId(t) for t in (daily or set())),
        profile_topic_tag_ids=frozenset(TagId(t) for t in (profile or set())),
        encounters_by_peer=encounters_by_peer,
    )


def test_score_returns_score_vo_in_range() -> None:
    service = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    a = _candidate("a", dept="d-1", daily={"t1"})
    b = _candidate("b", dept="d-2", daily={"t1"})
    score = service.score(a, b, _AS_OF)
    assert isinstance(score, Score)
    assert 0.0 <= score.value <= 1.0


def test_worst_case_is_zero() -> None:
    # 同部署、タグ一致 0、直近同席複数回 → raw が pair_score_raw_min 付近
    service = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    recent = [_AS_OF - timedelta(days=1)] * 10
    a = _candidate("a", dept="d-1", encounters={"b": recent})
    b = _candidate("b", dept="d-1")
    score = service.score(a, b, _AS_OF)
    assert score.value < 0.1


def test_best_case_is_near_one() -> None:
    # 異部署、タグ完全一致、同席 0
    service = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    a = _candidate("a", dept="d-1", daily={"t1", "t2"})
    b = _candidate("b", dept="d-2", daily={"t1", "t2"})
    score = service.score(a, b, _AS_OF)
    assert score.value > 0.95


def test_different_department_scores_higher_than_same() -> None:
    service = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    a_same = _candidate("a", dept="d-1", daily={"t1"})
    b_same = _candidate("b", dept="d-1", daily={"t1"})
    a_diff = _candidate("a", dept="d-1", daily={"t1"})
    b_diff = _candidate("b", dept="d-2", daily={"t1"})
    assert service.score(a_diff, b_diff, _AS_OF).value > service.score(a_same, b_same, _AS_OF).value


def test_raw_ordering_preserved_in_normalized() -> None:
    service = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    # topic 一致度だけ変えて順序を確認
    a = _candidate("a", dept="d-1", daily={"t1", "t2", "t3"})
    b_high = _candidate("b", dept="d-2", daily={"t1", "t2", "t3"})
    b_low = _candidate("b", dept="d-2", daily={"t4"})
    assert service.score(a, b_high, _AS_OF).value > service.score(a, b_low, _AS_OF).value


def test_profile_topic_tags_used_when_daily_empty() -> None:
    # daily が空のときは profile にフォールバックして tag 一致が効く
    service = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    a = _candidate("a", dept="d-1", profile={"t1"})
    b_match = _candidate("b", dept="d-2", daily={"t1"})
    b_miss = _candidate("b", dept="d-2", daily={"t99"})
    assert service.score(a, b_match, _AS_OF).value > service.score(a, b_miss, _AS_OF).value


def test_daily_topic_tags_take_precedence_over_profile() -> None:
    # daily が非空なら profile は無視される
    service = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    a = _candidate("a", dept="d-1", daily={"t-daily"}, profile={"t-profile"})
    b_via_daily = _candidate("b", dept="d-2", daily={"t-daily"})
    b_via_profile = _candidate("b", dept="d-2", daily={"t-profile"})
    # a の topic は daily={t-daily} として評価されるので、b_via_daily の方が高スコア
    assert service.score(a, b_via_daily, _AS_OF).value > service.score(a, b_via_profile, _AS_OF).value
