from datetime import UTC
from datetime import datetime

import grpc

from generated.internal.matchmaking.v1 import matching_pb2
from generated.internal.matchmaking.v1.matching_pb2_grpc import MatchmakingServiceServicer
from matching.application.create_matches_use_case import CreateMatchesUseCase
from matching.interface.mapper import to_buddy_groups
from matching.interface.mapper import to_response
from matching.interface.mapper import to_user_ids


class MatchingServicer(MatchmakingServiceServicer):
    def __init__(self, use_case: CreateMatchesUseCase) -> None:
        self._use_case = use_case

    def CreateMatches(  # noqa: N802  # gRPC 生成コードの命名規約に合わせる
        self,
        request: matching_pb2.CreateMatchesRequest,
        context: grpc.ServicerContext,
    ) -> matching_pb2.CreateMatchesResponse:
        try:
            user_ids = to_user_ids(request)
            buddy_groups = to_buddy_groups(request)
            as_of = datetime.now(tz=UTC)
            result = self._use_case.execute(user_ids, as_of, buddy_groups)
            return to_response(result)
        except Exception:
            context.set_code(grpc.StatusCode.INTERNAL)
            context.set_details("Internal server error")
            return matching_pb2.CreateMatchesResponse()
