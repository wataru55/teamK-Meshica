from __future__ import annotations

import pytest

from matching.infrastructure.grouping._party_size_planner import PartySizePlanner


@pytest.fixture
def planner() -> PartySizePlanner:
    return PartySizePlanner()


class TestBelowMin:
    @pytest.mark.parametrize("n", [0, 1, 2, 3])
    def test_below_min_returns_empty(self, planner: PartySizePlanner, n: int) -> None:
        assert planner.plan(n) == []


class TestExactSums:
    def test_n4_is_single_party_of_4(self, planner: PartySizePlanner) -> None:
        assert planner.plan(4) == [4]

    def test_n8_is_two_parties_of_4(self, planner: PartySizePlanner) -> None:
        assert planner.plan(8) == [4, 4]

    def test_n9_absorbs_to_avoid_singleton(self, planner: PartySizePlanner) -> None:
        assert planner.plan(9) == [4, 5]

    def test_n10_uses_4_and_6_over_5_and_5(self, planner: PartySizePlanner) -> None:
        # priority: count4 多 -> [4,6] が [5,5] より上位
        assert planner.plan(10) == [4, 6]

    def test_n11_uses_5_and_6(self, planner: PartySizePlanner) -> None:
        assert planner.plan(11) == [5, 6]

    def test_n12_uses_three_4s(self, planner: PartySizePlanner) -> None:
        assert planner.plan(12) == [4, 4, 4]

    def test_n13_uses_two_4s_and_5(self, planner: PartySizePlanner) -> None:
        assert planner.plan(13) == [4, 4, 5]

    def test_n14_uses_two_4s_and_6(self, planner: PartySizePlanner) -> None:
        assert planner.plan(14) == [4, 4, 6]


class TestPartialMatched:
    def test_n7_uses_6_to_minimize_unmatched(self, planner: PartySizePlanner) -> None:
        # 優先度ルール: matched_people 最大 ([6] は 6 matched, [4] は 4 matched)
        # → [6] が選ばれて 1 人 unmatched
        assert planner.plan(7) == [6]
