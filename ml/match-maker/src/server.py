import argparse
import logging
import os
import sys
from concurrent import futures

import grpc

from generated.internal.matchmaking.v1.matching_pb2_grpc import add_MatchmakingServiceServicer_to_server
from matching.application.create_matches_use_case import CreateMatchesUseCase
from matching.application.grouping_algorithm_port import GroupingAlgorithm
from matching.domain.model.ids import DepartmentId
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.repository.match_candidate_repository import MatchCandidateRepository
from matching.domain.service.compatibility_scoring import CompatibilityScoringService
from matching.domain.service.group_harmony import GroupHarmonyService
from matching.infrastructure.greedy_grouping_algorithm import GreedyGroupingAlgorithm
from matching.infrastructure.in_memory_match_candidate_repository import InMemoryMatchCandidateRepository
from matching.infrastructure.random_grouping_algorithm import RandomGroupingAlgorithm
from matching.interface.servicer import MatchingServicer
from sentry_observer import configure_sentry

_DEFAULT_PORT = "50051"
_DEFAULT_MAX_WORKERS = 10
_DEFAULT_GROUPING = "random"
_SUPPORTED_GROUPINGS = ("random", "greedy")
_DEFAULT_LOG_LEVEL = "INFO"
_LOG_FORMAT = "%(asctime)s %(levelname)s %(name)s %(message)s"

_logger = logging.getLogger(__name__)


def resolve_log_level(env: dict[str, str] | None = None) -> str:
    source = env if env is not None else os.environ
    raw = source.get("MATCHMAKER_LOG_LEVEL", _DEFAULT_LOG_LEVEL).strip().upper()
    if raw not in {"DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"}:
        return _DEFAULT_LOG_LEVEL
    return raw


def configure_logging(level: str | None = None) -> None:
    """root logger を INFO 既定で初期化する。"""
    if logging.getLogger().handlers:
        return
    logging.basicConfig(
        level=level or resolve_log_level(),
        format=_LOG_FORMAT,
    )


def resolve_port(env: dict[str, str] | None = None) -> str:
    source = env if env is not None else os.environ
    return source.get("GRPC_PORT", _DEFAULT_PORT)


def resolve_max_workers(env: dict[str, str] | None = None) -> int:
    source = env if env is not None else os.environ
    raw = source.get("GRPC_MAX_WORKERS")
    if raw is None:
        return _DEFAULT_MAX_WORKERS
    try:
        value = int(raw)
    except ValueError:
        return _DEFAULT_MAX_WORKERS
    if value <= 0:
        return _DEFAULT_MAX_WORKERS
    return value


def resolve_grouping_algorithm(env: dict[str, str] | None = None) -> str:
    source = env if env is not None else os.environ
    raw = source.get("MATCHMAKER_GROUPING", _DEFAULT_GROUPING).strip().lower()
    if raw not in _SUPPORTED_GROUPINGS:
        return _DEFAULT_GROUPING
    return raw


def _build_grouping(
    name: str,
    compatibility: CompatibilityScoringService,
) -> GroupingAlgorithm:
    if name == "greedy":
        return GreedyGroupingAlgorithm(compatibility=compatibility)
    return RandomGroupingAlgorithm()


def build_servicer(
    grouping_name: str = _DEFAULT_GROUPING,
    repository: MatchCandidateRepository | None = None,
) -> MatchingServicer:
    """gRPC Servicer を組み立てる。 """
    policy = DEFAULT_SCORING_POLICY
    compatibility = CompatibilityScoringService(policy)
    harmony = GroupHarmonyService(compatibility)
    if repository is None:
        # backend の TAG / 部署 read model が入るまでの暫定措置。
        # SqlMatchCandidateRepository に差し替え時にこの default は不要。
        repository = InMemoryMatchCandidateRepository(default_department=DepartmentId("unset"))
    grouping = _build_grouping(grouping_name, compatibility)
    use_case = CreateMatchesUseCase(
        repository=repository,
        grouping=grouping,
        harmony=harmony,
        algorithm_name=grouping_name,
    )
    return MatchingServicer(use_case)


def serve(port: str, max_workers: int, grouping_name: str) -> None:
    configure_logging()
    configure_sentry()
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=max_workers))
    add_MatchmakingServiceServicer_to_server(build_servicer(grouping_name), server)
    server.add_insecure_port(f"[::]:{port}")
    server.start()
    _logger.info(
        "grpc_server_started port=%s algorithm=%s max_workers=%d",
        port,
        grouping_name,
        max_workers,
        extra={
            "event": "grpc_server_started",
            "port": port,
            "algorithm": grouping_name,
            "max_workers": max_workers,
        },
    )
    server.wait_for_termination()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", default=resolve_port())
    parser.add_argument("--max-workers", type=int, default=resolve_max_workers())
    parser.add_argument(
        "--grouping",
        choices=_SUPPORTED_GROUPINGS,
        default=resolve_grouping_algorithm(),
    )
    args = parser.parse_args()
    sys.exit(
        serve(
            port=args.port,
            max_workers=args.max_workers,
            grouping_name=args.grouping,
        )
    )
