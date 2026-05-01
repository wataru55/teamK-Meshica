from __future__ import annotations

from generated.internal.matchmaking.v1 import matching_pb2
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.matching_result import MatchingResult
from matching.domain.model.user_id import UserId


def to_user_ids(request: matching_pb2.CreateMatchesRequest) -> list[UserId]:
    return [UserId(uid) for uid in request.user_ids]


def to_buddies(request: matching_pb2.CreateMatchesRequest) -> list[Buddy]:
    return [
        Buddy(
            buddy_id=BuddyId(group.buddy_id),
            user_ids=tuple(UserId(uid) for uid in group.user_ids),  # type: ignore[arg-type]
        )
        for group in request.buddy_groups
    ]


def to_response(result: MatchingResult) -> matching_pb2.CreateMatchesResponse:
    return matching_pb2.CreateMatchesResponse(
        parties=[matching_pb2.Party(user_ids=[u.value for u in party.members]) for party in result.parties],
        unmatched_user_ids=[u.value for u in result.unmatched_user_ids],
        unmatched_buddy_ids=[buddy_id.value for buddy_id in result.unmatched_buddy_ids],
    )
