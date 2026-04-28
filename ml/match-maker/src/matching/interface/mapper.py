from generated.internal.matchmaking.v1 import matching_pb2
from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import UserId


def to_user_ids(request: matching_pb2.CreateMatchesRequest) -> list[UserId]:
    return [UserId(uid) for uid in request.user_ids]


def to_buddy_groups(request: matching_pb2.CreateMatchesRequest) -> list[BuddyGroup]:
    return [
        BuddyGroup(
            buddy_id=BuddyId(group.buddy_id),
            user_ids=tuple(UserId(uid) for uid in group.user_ids),  # type: ignore[arg-type]
        )
        for group in request.buddy_groups
    ]


def to_response(
    result: GroupingResult,
) -> matching_pb2.CreateMatchesResponse:
    return matching_pb2.CreateMatchesResponse(
        parties=[matching_pb2.Party(user_ids=[u.value for u in party.members]) for party in result.parties],
        unmatched_user_ids=[u.value for u in result.unmatched_user_ids],
        unmatched_buddy_ids=[buddy_id.value for buddy_id in result.unmatched_buddy_ids],
    )
