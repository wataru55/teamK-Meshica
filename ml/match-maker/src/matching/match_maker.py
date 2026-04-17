import grpc
from generated.internal.matchmaking.v1 import matching_pb2
from generated.internal.matchmaking.v1.matching_pb2_grpc import MatchmakingServiceServicer

from matching.algorithm import MatchingAlgorithm


class MatchmakingService(MatchmakingServiceServicer):
    def __init__(self, algorithm: MatchingAlgorithm) -> None:
        self.algorithm = algorithm

    def CreateMatches(  # noqa: N802
        self,
        request: matching_pb2.CreateMatchesRequest,
        context: grpc.ServicerContext,
    ) -> matching_pb2.CreateMatchesResponse:
        try:
            user_ids = list(request.user_ids)
            parties, unmatched = self.algorithm.match(user_ids)
            return matching_pb2.CreateMatchesResponse(
                parties=[matching_pb2.Party(user_ids=p) for p in parties],
                unmatched_user_ids=unmatched,
            )
        except Exception:
            context.set_code(grpc.StatusCode.INTERNAL)
            context.set_details("Internal server error")
            return matching_pb2.CreateMatchesResponse()
