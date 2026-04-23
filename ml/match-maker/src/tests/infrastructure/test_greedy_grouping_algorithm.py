import random
from datetime import UTC
from datetime import datetime

import pytest

from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.compatibility_scoring import CompatibilityScoringService
from matching.infrastructure.greedy_grouping_algorithm import GreedyGroupingAlgorithm

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


def _make_algorithm(seed: int = 0) -> GreedyGroupingAlgorithm:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    return GreedyGroupingAlgorithm(
        compatibility=compatibility,
        rng_factory=lambda: random.Random(seed),
    )


def _candidate(
    uid: str,
    *,
    dept: str = "d-1",
    topic_tags: tuple[str, ...] = (),
    profile_tags: tuple[str, ...] = (),
) -> MatchCandidate:
    return MatchCandidate(
        user_id=UserId(uid),
        leaf_department_id=DepartmentId(dept),
        daily_topic_tag_ids=frozenset(TagId(t) for t in topic_tags),
        profile_topic_tag_ids=frozenset(TagId(t) for t in profile_tags),
    )


def _build(candidates_list: list[MatchCandidate]) -> dict[UserId, MatchCandidate]:
    return {c.user_id: c for c in candidates_list}


def test_empty_input_returns_empty() -> None:
    algo = _make_algorithm()
    parties, unmatched = algo.group({}, _AS_OF)
    assert parties == []
    assert unmatched == []


def test_below_min_size_all_unmatched() -> None:
    algo = _make_algorithm()
    candidates = _build([_candidate("u1"), _candidate("u2"), _candidate("u3")])
    parties, unmatched = algo.group(candidates, _AS_OF)
    assert parties == []
    assert set(unmatched) == set(candidates.keys())


def test_exact_four_forms_single_group() -> None:
    algo = _make_algorithm()
    candidates = _build([_candidate(f"u{i}") for i in range(4)])
    parties, unmatched = algo.group(candidates, _AS_OF)
    assert len(parties) == 1
    assert len(parties[0]) == 4
    assert unmatched == []


def test_all_sizes_within_bounds() -> None:
    algo = _make_algorithm(seed=42)
    candidates = _build([_candidate(f"u{i:02d}") for i in range(25)])
    parties, unmatched = algo.group(candidates, _AS_OF)
    for p in parties:
        assert 4 <= len(p) <= 6
    # すべての party が unique な UserId を持ち、その合計 + unmatched = 入力
    all_assigned = [u for party in parties for u in party]
    assert len(set(all_assigned)) == len(all_assigned)
    assert set(all_assigned) | set(unmatched) == set(candidates.keys())
    assert len(unmatched) < 4


def test_seed_reproducibility() -> None:
    candidates = _build([_candidate(f"u{i:02d}") for i in range(13)])
    algo1 = _make_algorithm(seed=7)
    algo2 = _make_algorithm(seed=7)
    result1 = algo1.group(candidates, _AS_OF)
    result2 = algo2.group(candidates, _AS_OF)
    assert result1 == result2


def test_different_seeds_run_independently() -> None:
    candidates = _build([_candidate(f"u{i:02d}", dept=f"d-{i % 3}", topic_tags=(f"t-{i % 4}",)) for i in range(12)])
    r1 = _make_algorithm(seed=1).group(candidates, _AS_OF)
    r2 = _make_algorithm(seed=999).group(candidates, _AS_OF)
    assert _make_algorithm(seed=1).group(candidates, _AS_OF) == r1
    assert _make_algorithm(seed=999).group(candidates, _AS_OF) == r2


def test_prefers_different_departments_over_same_dept() -> None:
    candidates = _build(
        [
            _candidate("a1", dept="A"),
            _candidate("a2", dept="A"),
            _candidate("a3", dept="A"),
            _candidate("b1", dept="B"),
            _candidate("b2", dept="C"),
            _candidate("b3", dept="D"),
        ]
    )
    algo = _make_algorithm(seed=0)
    parties, unmatched = algo.group(candidates, _AS_OF)
    assert unmatched == []
    assert len(parties) >= 1
    for p in parties:
        depts = {candidates[u].leaf_department_id for u in p}
        assert len(depts) >= 2  # 同一部署のみの group は作られない


@pytest.mark.parametrize("pool_size", [4, 5, 6, 7, 8, 10, 15, 20])
def test_response_invariant_across_sizes(pool_size: int) -> None:
    algo = _make_algorithm(seed=pool_size)
    candidates = _build([_candidate(f"u{i:02d}", dept=f"d-{i % 3}") for i in range(pool_size)])
    parties, unmatched = algo.group(candidates, _AS_OF)

    # サイズ制約
    for p in parties:
        assert 4 <= len(p) <= 6

    # 分配完全性
    assigned = [u for p in parties for u in p]
    assert set(assigned) | set(unmatched) == set(candidates.keys())
    assert len(set(assigned)) + len(set(unmatched)) == len(candidates)  # 重複なし
