from __future__ import annotations

from collections.abc import Mapping
from concurrent import futures
from datetime import datetime

import grpc
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from generated.internal.matchmaking.v1.matching_pb2_grpc import add_MatchmakingServiceServicer_to_server
from matching.application.run_matchmaking_use_case import RunMatchmakingUseCase
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.domain.repository.user_repository import UserRepository
from matching.domain.service.distance_policy import DistancePolicy
from matching.domain.service.distance_policy import DistancePolicyFactory
from matching.infrastructure.grouping.proximity_greedy_algorithm import ProximityGreedyAlgorithm
from matching.infrastructure.policy.encounter_aware_distance_policy import EncounterAwareDistancePolicy
from matching.infrastructure.policy.exponential_decay_encounter_policy import ExponentialDecayEncounterPolicy
from matching.infrastructure.policy.haversine_distance_policy import HaversineDistancePolicy
from matching.infrastructure.region.default_regions import build_default_regions
from matching.infrastructure.repository.postgres_user_repository import PostgresUserRepository
from matching.interface.grpc.servicer import MatchingServicer

_ALGORITHM_NAME = "proximity-greedy"


def _build_repository(
    *,
    database_url: str,
    pool_pre_ping: bool,
    pool_size: int,
    max_overflow: int,
) -> UserRepository:
    engine = create_engine(
        database_url,
        pool_pre_ping=pool_pre_ping,
        pool_size=pool_size,
        max_overflow=max_overflow,
    )
    session_factory = sessionmaker(bind=engine, expire_on_commit=False)
    return PostgresUserRepository(session_factory=session_factory)


def build_distance_policy_factory(
    *,
    alpha: float,
    decay_days: float,
    window_days: float,
) -> DistancePolicyFactory:
    base: DistancePolicy = HaversineDistancePolicy()
    encounter_policy = ExponentialDecayEncounterPolicy(
        decay_days=decay_days,
        window_days=window_days,
    )

    def _factory(users: Mapping[UserId, User], as_of: datetime) -> DistancePolicy:
        return EncounterAwareDistancePolicy(
            base=base,
            encounter_policy=encounter_policy,
            alpha=alpha,
            users=users,
            as_of=as_of,
        )

    return _factory


def build_server(
    *,
    database_url: str,
    region_radius_meters: float,
    encounter_alpha: float,
    encounter_decay_days: float,
    encounter_window_days: float,
    db_pool_pre_ping: bool,
    db_pool_size: int,
    db_max_overflow: int,
    max_workers: int,
    repository: UserRepository | None = None,
) -> grpc.Server:
    """Wire all matchmaking dependencies into a ``grpc.Server`` instance.

    The returned server is fully configured with the ``MatchmakingService`` servicer
    but is **not bound to a port** and **not started** yet. Callers (typically
    ``matching.cmd.main.serve``) own the port binding and lifecycle.
    """
    if repository is None:
        repository = _build_repository(
            database_url=database_url,
            pool_pre_ping=db_pool_pre_ping,
            pool_size=db_pool_size,
            max_overflow=db_max_overflow,
        )
    regions = build_default_regions(radius_meters=region_radius_meters)
    distance_policy_factory = build_distance_policy_factory(
        alpha=encounter_alpha,
        decay_days=encounter_decay_days,
        window_days=encounter_window_days,
    )
    grouping = ProximityGreedyAlgorithm(distance_policy_factory=distance_policy_factory)
    use_case = RunMatchmakingUseCase(
        repository=repository,
        grouping=grouping,
        regions=regions,
        algorithm_name=_ALGORITHM_NAME,
    )
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=max_workers))
    add_MatchmakingServiceServicer_to_server(MatchingServicer(use_case), server)
    return server
