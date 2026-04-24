from collections.abc import Iterator
from concurrent import futures

import grpc
import pytest
from internal.matchmaking.v1 import matching_pb2
from internal.matchmaking.v1.matching_pb2_grpc import MatchmakingServiceStub
from internal.matchmaking.v1.matching_pb2_grpc import add_MatchmakingServiceServicer_to_server

from matching.application.create_matches_use_case import CreateMatchesUseCase
from matching.domain.model.ids import DepartmentId
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.compatibility_scoring import CompatibilityScoringService
from matching.domain.service.group_harmony import GroupHarmonyService
from matching.infrastructure.in_memory_match_candidate_repository import InMemoryMatchCandidateRepository
from matching.infrastructure.random_grouping_algorithm import RandomGroupingAlgorithm
from matching.interface.servicer import MatchingServicer

_TEST_PORT = "50052"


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


@pytest.fixture(scope="module")
def grpc_stub() -> Iterator[MatchmakingServiceStub]:
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=1))
    add_MatchmakingServiceServicer_to_server(_build_servicer(), server)
    server.add_insecure_port(f"[::]:{_TEST_PORT}")
    server.start()

    channel = grpc.insecure_channel(f"localhost:{_TEST_PORT}")
    stub = MatchmakingServiceStub(channel)

    yield stub

    channel.close()
    server.stop(grace=None)


def test_create_matches_returns_correct_response(grpc_stub: MatchmakingServiceStub) -> None:
    user_ids = [f"user-{i}" for i in range(8)]
    response = grpc_stub.CreateMatches(matching_pb2.CreateMatchesRequest(user_ids=user_ids))

    result_ids = [uid for party in response.parties for uid in party.user_ids] + list(response.unmatched_user_ids)
    assert set(result_ids) == set(user_ids)
    assert len(result_ids) == len(user_ids)


def test_create_matches_empty_input(grpc_stub: MatchmakingServiceStub) -> None:
    response = grpc_stub.CreateMatches(matching_pb2.CreateMatchesRequest(user_ids=[]))
    assert list(response.parties) == []
    assert list(response.unmatched_user_ids) == []


def test_create_matches_below_min_size(grpc_stub: MatchmakingServiceStub) -> None:
    user_ids = ["user-0", "user-1"]
    response = grpc_stub.CreateMatches(matching_pb2.CreateMatchesRequest(user_ids=user_ids))
    assert list(response.parties) == []
    assert set(response.unmatched_user_ids) == set(user_ids)
