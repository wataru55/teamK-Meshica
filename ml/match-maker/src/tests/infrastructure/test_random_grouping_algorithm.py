import random
from datetime import UTC
from datetime import datetime

import pytest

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
    return RandomGroupingAlgorithm()


@pytest.mark.parametrize(
    ("pool_size", "expected_party_sizes"),
    [
        (3, [3]),
        (4, [4]),
        (7, [4, 3]),
        (8, [4, 4]),
        (10, [5, 5]),
        (13, [5, 4, 4]),
        (25, [5, 4, 4, 4, 4, 4]),
    ],
)
def test_party_sizes(
    algorithm: RandomGroupingAlgorithm,
    pool_size: int,
    expected_party_sizes: list[int],
) -> None:
    random.seed(0)
    parties, unmatched = algorithm.group(_candidates(pool_size), _AS_OF)
    actual_sizes = sorted([len(p) for p in parties], reverse=True)
    assert actual_sizes == sorted(expected_party_sizes, reverse=True)
    assert unmatched == []


def test_user_ids_union_equals_input(algorithm: RandomGroupingAlgorithm) -> None:
    random.seed(0)
    candidates = _candidates(13)
    parties, unmatched = algorithm.group(candidates, _AS_OF)
    result_ids = [uid for party in parties for uid in party] + unmatched
    assert set(result_ids) == set(candidates.keys())
    assert len(result_ids) == len(candidates)


def test_below_min_size_all_unmatched(algorithm: RandomGroupingAlgorithm) -> None:
    candidates = _candidates(2)
    parties, unmatched = algorithm.group(candidates, _AS_OF)
    assert parties == []
    assert set(unmatched) == set(candidates.keys())


def test_empty_input_returns_empty(algorithm: RandomGroupingAlgorithm) -> None:
    parties, unmatched = algorithm.group({}, _AS_OF)
    assert parties == []
    assert unmatched == []
