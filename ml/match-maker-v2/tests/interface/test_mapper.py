from __future__ import annotations

from generated.internal.matchmaking.v1 import matching_pb2
from matching.domain.model.buddy import BuddyId
from matching.domain.model.ids import Party
from matching.domain.model.matching_result import MatchingResult
from matching.domain.model.user_id import UserId
from matching.interface.grpc.mapper import to_buddies
from matching.interface.grpc.mapper import to_response
from matching.interface.grpc.mapper import to_user_ids


class TestMapper:
    def test_to_user_ids(self) -> None:
        request = matching_pb2.CreateMatchesRequest(user_ids=["u1", "u2"])
        assert to_user_ids(request) == [UserId("u1"), UserId("u2")]

    def test_to_buddies(self) -> None:
        request = matching_pb2.CreateMatchesRequest(
            user_ids=[],
            buddy_groups=[
                matching_pb2.BuddyGroup(buddy_id="b1", user_ids=["u1", "u2"]),
            ],
        )
        buddies = to_buddies(request)
        assert len(buddies) == 1
        assert buddies[0].buddy_id == BuddyId("b1")
        assert buddies[0].user_ids == (UserId("u1"), UserId("u2"))

    def test_to_response(self) -> None:
        result = MatchingResult(
            parties=[Party(members=(UserId("u1"), UserId("u2"), UserId("u3"), UserId("u4")))],
            unmatched_user_ids=[UserId("u5")],
            unmatched_buddy_ids=[BuddyId("b1")],
        )
        response = to_response(result)
        assert len(response.parties) == 1
        assert list(response.parties[0].user_ids) == ["u1", "u2", "u3", "u4"]
        assert list(response.unmatched_user_ids) == ["u5"]
        assert list(response.unmatched_buddy_ids) == ["b1"]
