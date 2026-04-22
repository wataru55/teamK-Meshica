from generated.internal.matchmaking.v1 import matching_pb2
from matching.domain.model.ids import UserId


def to_user_ids(request: matching_pb2.CreateMatchesRequest) -> list[UserId]:
    return [UserId(uid) for uid in request.user_ids]


def to_response(
    parties: list[list[UserId]],
    unmatched: list[UserId],
) -> matching_pb2.CreateMatchesResponse:
    return matching_pb2.CreateMatchesResponse(
        parties=[matching_pb2.Party(user_ids=[u.value for u in party]) for party in parties],
        unmatched_user_ids=[u.value for u in unmatched],
    )
