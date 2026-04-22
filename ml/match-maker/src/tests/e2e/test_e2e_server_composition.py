from __future__ import annotations

import pytest

from matching.infrastructure.greedy_grouping_algorithm import GreedyGroupingAlgorithm
from matching.infrastructure.random_grouping_algorithm import RandomGroupingAlgorithm
from matching.interface.servicer import MatchingServicer
from server import build_servicer
from server import resolve_grouping_algorithm


def _extract_grouping(servicer: MatchingServicer) -> object:
    """テスト目的で private attribute にアクセスして grouping 実体を取り出す。"""
    use_case = servicer._use_case  # noqa: SLF001
    return use_case._grouping  # noqa: SLF001


@pytest.mark.e2e
class TestBuildServicerComposition:
    def test_random_wires_random_grouping(self) -> None:
        servicer = build_servicer("random")
        assert isinstance(_extract_grouping(servicer), RandomGroupingAlgorithm)

    def test_greedy_wires_greedy_grouping(self) -> None:
        servicer = build_servicer("greedy")
        assert isinstance(_extract_grouping(servicer), GreedyGroupingAlgorithm)


@pytest.mark.e2e
class TestEnvToServicer:
    def test_env_greedy_flows_to_servicer(self, monkeypatch: pytest.MonkeyPatch) -> None:
        monkeypatch.setenv("MATCHMAKER_GROUPING", "greedy")
        resolved = resolve_grouping_algorithm()
        servicer = build_servicer(resolved)
        assert isinstance(_extract_grouping(servicer), GreedyGroupingAlgorithm)

    def test_env_random_flows_to_servicer(self, monkeypatch: pytest.MonkeyPatch) -> None:
        monkeypatch.setenv("MATCHMAKER_GROUPING", "random")
        resolved = resolve_grouping_algorithm()
        servicer = build_servicer(resolved)
        assert isinstance(_extract_grouping(servicer), RandomGroupingAlgorithm)

    def test_invalid_env_falls_back_to_random_in_wiring(
        self, monkeypatch: pytest.MonkeyPatch
    ) -> None:
        monkeypatch.setenv("MATCHMAKER_GROUPING", "nonexistent")
        resolved = resolve_grouping_algorithm()
        servicer = build_servicer(resolved)
        assert isinstance(_extract_grouping(servicer), RandomGroupingAlgorithm)

    def test_missing_env_defaults_to_random_in_wiring(
        self, monkeypatch: pytest.MonkeyPatch
    ) -> None:
        monkeypatch.delenv("MATCHMAKER_GROUPING", raising=False)
        resolved = resolve_grouping_algorithm()
        servicer = build_servicer(resolved)
        assert isinstance(_extract_grouping(servicer), RandomGroupingAlgorithm)
