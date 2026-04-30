import random
from datetime import UTC
from datetime import datetime

import pytest

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.infrastructure.random_grouping_algorithm import RandomGroupingAlgorithm

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


def _candidates(pool_size: int) -> dict[UserId, MatchCandidate]:
    return {
        UserId(f"user-{i}"): MatchCandidate(
            user_id=UserId(f"user-{i}"),
            leaf_department_id=DepartmentId("d-1"),
        )
        for i in range(pool_size)
    }


@pytest.fixture
def algorithm() -> RandomGroupingAlgorithm:
    return RandomGroupingAlgorithm(rng=random.Random(0))


@pytest.mark.parametrize(
    ("pool_size", "expected_party_sizes", "expected_unmatched_count"),
    [
        (4, [4], 0),
        (5, [5], 0),
        (6, [6], 0),
        (7, [6], 1),
        (8, [4, 4], 0),
        (10, [6, 4], 0),
        (13, [5, 4, 4], 0),
        (25, [5, 4, 4, 4, 4, 4], 0),
    ],
)
def test_party_sizes(
    algorithm: RandomGroupingAlgorithm,
    pool_size: int,
    expected_party_sizes: list[int],
    expected_unmatched_count: int,
) -> None:
    result = algorithm.group(_candidates(pool_size), _AS_OF)
    actual_sizes = sorted([len(p) for p in result.parties], reverse=True)
    assert actual_sizes == sorted(expected_party_sizes, reverse=True)
    assert len(result.unmatched_user_ids) == expected_unmatched_count
    assert result.unmatched_buddy_ids == []


def test_user_ids_union_equals_input(algorithm: RandomGroupingAlgorithm) -> None:
    candidates = _candidates(13)
    result = algorithm.group(candidates, _AS_OF)
    result_ids = [uid for party in result.parties for uid in party] + result.unmatched_user_ids
    assert set(result_ids) == set(candidates.keys())
    assert len(result_ids) == len(candidates)


def test_below_min_size_all_unmatched(algorithm: RandomGroupingAlgorithm) -> None:
    candidates = _candidates(3)
    result = algorithm.group(candidates, _AS_OF)
    assert result.parties == []
    assert set(result.unmatched_user_ids) == set(candidates.keys())
    assert result.unmatched_buddy_ids == []


def test_empty_input_returns_empty(algorithm: RandomGroupingAlgorithm) -> None:
    result = algorithm.group({}, _AS_OF)
    assert result.parties == []
    assert result.unmatched_user_ids == []
    assert result.unmatched_buddy_ids == []


def test_buddy_group_is_kept_in_same_party(algorithm: RandomGroupingAlgorithm) -> None:
    single_candidates = _candidates(2)
    buddy_group = BuddyGroup(
        buddy_id=BuddyId("b1"),
        user_ids=(UserId("buddy-1"), UserId("buddy-2")),
    )

    result = algorithm.group(single_candidates, _AS_OF, [buddy_group])

    assert len(result.parties) == 1
    assert set(result.parties[0]) == {
        UserId("user-0"),
        UserId("user-1"),
        UserId("buddy-1"),
        UserId("buddy-2"),
    }
    assert result.unmatched_buddy_ids == []


def test_below_min_size_with_buddy_splits_unmatched_fields(
    algorithm: RandomGroupingAlgorithm,
) -> None:
    single_candidates = _candidates(1)
    buddy_group = BuddyGroup(
        buddy_id=BuddyId("b1"),
        user_ids=(UserId("buddy-1"), UserId("buddy-2")),
    )

    result = algorithm.group(single_candidates, _AS_OF, [buddy_group])

    assert result.parties == []
    assert result.unmatched_user_ids == [UserId("user-0")]
    assert result.unmatched_buddy_ids == [BuddyId("b1")]


def test_all_buddy_n10_prefers_4_and_6_over_5_and_5(
    algorithm: RandomGroupingAlgorithm,
) -> None:
    """全員 buddy で N=10 (B=5) のとき、[5,5] は buddy 分割なしでは組めないので infeasible。"""
    buddy_groups = [
        BuddyGroup(
            buddy_id=BuddyId(f"b{i}"),
            user_ids=(UserId(f"buddy-{i}-a"), UserId(f"buddy-{i}-b")),
        )
        for i in range(5)
    ]

    result = algorithm.group({}, _AS_OF, buddy_groups)

    party_sizes = sorted(len(p) for p in result.parties)
    assert party_sizes == [4, 6]
    assert result.unmatched_user_ids == []
    assert result.unmatched_buddy_ids == []

    expected_users = {uid for g in buddy_groups for uid in g.user_ids}
    assigned_users = {uid for p in result.parties for uid in p}
    assert assigned_users == expected_users

    for party in result.parties:
        party_set = set(party)
        for g in buddy_groups:
            u1, u2 = g.user_ids
            assert (u1 in party_set) == (u2 in party_set), f"buddy {g.buddy_id.value} split across parties"
