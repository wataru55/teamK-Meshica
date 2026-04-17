import random

import pytest

from matching.algorithm import RandomMatchingAlgorithm


@pytest.fixture
def algorithm() -> RandomMatchingAlgorithm:
    return RandomMatchingAlgorithm()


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
def test_party_sizes(algorithm: RandomMatchingAlgorithm, pool_size: int, expected_party_sizes: list[int]) -> None:
    random.seed(0)
    user_ids = [f"user-{i}" for i in range(pool_size)]
    parties, unmatched = algorithm.match(user_ids)
    actual_sizes = sorted([len(p) for p in parties], reverse=True)
    assert actual_sizes == sorted(expected_party_sizes, reverse=True)
    assert unmatched == []


def test_user_ids_union_equals_input(algorithm: RandomMatchingAlgorithm) -> None:
    random.seed(0)
    user_ids = [f"user-{i}" for i in range(13)]
    parties, unmatched = algorithm.match(user_ids)
    result_ids = [uid for party in parties for uid in party] + unmatched
    assert set(result_ids) == set(user_ids)
    assert len(result_ids) == len(user_ids)


def test_below_min_size_all_unmatched(algorithm: RandomMatchingAlgorithm) -> None:
    user_ids = ["user-0", "user-1"]
    parties, unmatched = algorithm.match(user_ids)
    assert parties == []
    assert set(unmatched) == set(user_ids)


def test_empty_list_returns_empty(algorithm: RandomMatchingAlgorithm) -> None:
    parties, unmatched = algorithm.match([])
    assert parties == []
    assert unmatched == []
