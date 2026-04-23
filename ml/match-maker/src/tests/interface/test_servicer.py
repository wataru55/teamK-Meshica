from collections.abc import Iterator
from typing import cast

import grpc
import pytest
from internal.matchmaking.v1 import matching_pb2

from matching.application.create_matches_use_case import CreateMatchesUseCase
from matching.domain.model.ids import DepartmentId
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.compatibility_scoring import CompatibilityScoringService
from matching.domain.service.group_harmony import GroupHarmonyService
from matching.infrastructure.in_memory_match_candidate_repository import InMemoryMatchCandidateRepository
from matching.infrastructure.random_grouping_algorithm import RandomGroupingAlgorithm
from matching.interface.servicer import MatchingServicer


class _DummyContext:
    def __init__(self) -> None:
        self.code: grpc.StatusCode | None = None
        self.details: str | None = None

    def set_code(self, code: grpc.StatusCode) -> None:
        self.code = code

    def set_details(self, details: str) -> None:
        self.details = details


def _build_servicer() -> MatchingServicer:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    harmony = GroupHarmonyService(compatibility)
    repository = InMemoryMatchCandidateRepository(default_department=DepartmentId("unset"))
    grouping = RandomGroupingAlgorithm()
    use_case = CreateMatchesUseCase(
        repository=repository,
        grouping=grouping,
        harmony=harmony,
    )
    return MatchingServicer(use_case)


@pytest.fixture
def servicer() -> Iterator[MatchingServicer]:
    yield _build_servicer()


def test_create_matches_returns_correct_response(servicer: MatchingServicer) -> None:
    user_ids = [f"user-{i}" for i in range(8)]
    response = servicer.CreateMatches(
        matching_pb2.CreateMatchesRequest(user_ids=user_ids),
        cast(grpc.ServicerContext, _DummyContext()),
    )

    result_ids = [uid for party in response.parties for uid in party.user_ids] + list(
        response.unmatched_user_ids
    )
    assert set(result_ids) == set(user_ids)
    assert len(result_ids) == len(user_ids)


def test_create_matches_empty_input(servicer: MatchingServicer) -> None:
    response = servicer.CreateMatches(
        matching_pb2.CreateMatchesRequest(user_ids=[]),
        cast(grpc.ServicerContext, _DummyContext()),
    )
    assert list(response.parties) == []
    assert list(response.unmatched_user_ids) == []
    assert list(response.unmatched_buddy_ids) == []


def test_create_matches_below_min_size(servicer: MatchingServicer) -> None:
    user_ids = ["user-0", "user-1", "user-2"]
    response = servicer.CreateMatches(
        matching_pb2.CreateMatchesRequest(user_ids=user_ids),
        cast(grpc.ServicerContext, _DummyContext()),
    )
    assert list(response.parties) == []
    assert set(response.unmatched_user_ids) == set(user_ids)


def test_create_matches_with_buddy_request(servicer: MatchingServicer) -> None:
    response = servicer.CreateMatches(
        matching_pb2.CreateMatchesRequest(
            user_ids=["user-0", "user-1"],
            buddy_groups=[
                matching_pb2.BuddyGroup(
                    buddy_id="b1",
                    user_ids=["buddy-0", "buddy-1"],
                )
            ],
        ),
        cast(grpc.ServicerContext, _DummyContext()),
    )

    assert len(response.parties) == 1
    assert sorted(response.parties[0].user_ids) == sorted(
        ["user-0", "user-1", "buddy-0", "buddy-1"]
    )
    assert list(response.unmatched_user_ids) == []
    assert list(response.unmatched_buddy_ids) == []
