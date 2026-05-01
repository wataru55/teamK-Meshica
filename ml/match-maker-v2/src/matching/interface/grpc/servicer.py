from __future__ import annotations

from datetime import UTC
from datetime import datetime

import grpc

from generated.internal.matchmaking.v1 import matching_pb2
from generated.internal.matchmaking.v1.matching_pb2_grpc import MatchmakingServiceServicer
from matching.application.run_matchmaking_use_case import RunMatchmakingUseCase
from matching.interface.grpc.mapper import to_buddies
from matching.interface.grpc.mapper import to_response
from matching.interface.grpc.mapper import to_user_ids
from matching.logger import get_logger

_logger = get_logger(__name__)


class MatchingServicer(MatchmakingServiceServicer):
    def __init__(self, use_case: RunMatchmakingUseCase) -> None:
        self._use_case = use_case

    def CreateMatches(  # noqa: N802 - gRPC 生成コードの命名規約に合わせる
        self,
        request: matching_pb2.CreateMatchesRequest,
        context: grpc.ServicerContext,
    ) -> matching_pb2.CreateMatchesResponse:
        try:
            user_ids = to_user_ids(request)
            buddies = to_buddies(request)
            as_of = datetime.now(tz=UTC)
            result = self._use_case.execute(user_ids, as_of, buddies)
            return to_response(result)
        except Exception:
            _logger.exception("create_matches_failed")
            context.set_code(grpc.StatusCode.INTERNAL)
            context.set_details("Internal server error")
            return matching_pb2.CreateMatchesResponse()
