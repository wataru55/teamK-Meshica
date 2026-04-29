from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.nodes import DestinationCenterNode
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState


def _state(users: list[User]) -> SearchNearbyDestinationState:
    return {
        "party_id": "party-1",
        "users": users,
        "start_at": None,
        "end_at": None,
        "price_level": None,
        "max_destination_count": None,
        "excluded_destination_names": [],
        "center_latitude": None,
        "center_longitude": None,
        "include_food_types": [],
        "food_type": None,
        "candidates": [],
        "destinations": [],
    }


class TestDestinationCenterNode:
    def test_run_calculates_center(self) -> None:
        """[正常系] 中心座標を計算する"""
        node = DestinationCenterNode()

        result = node.run(
            _state(
                [
                    User(id="user-1", bio="bio", latitude=35.0, longitude=139.0),
                    User(id="user-2", bio="bio", latitude=36.0, longitude=140.0),
                ]
            )
        )

        assert result["center_latitude"] == 35.5
        assert result["center_longitude"] == 139.5
