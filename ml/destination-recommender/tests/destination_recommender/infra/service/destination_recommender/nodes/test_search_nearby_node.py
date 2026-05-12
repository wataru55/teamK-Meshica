from typing import Any

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.nodes import SearchNearbyNode
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState


def _destination(name: str, rank: int) -> Destination:
    return Destination(
        rank=rank,
        name=name,
        latitude=35.0,
        longitude=139.0,
        url=f"https://example.com/{rank}",
        opening_hours=None,
        rating=4.0,
        rating_count=10,
        review="review",
        place_id=f"place-id-{rank}",
        image_url=f"https://lh3.googleusercontent.com/photo-{rank}",
    )


def _state() -> SearchNearbyDestinationState:
    return {
        "party_id": "party-1",
        "users": [User(id="user-1", bio="bio", latitude=35.0, longitude=139.0)],
        "start_at": None,
        "end_at": None,
        "price_level": 2,
        "max_destination_count": None,
        "excluded_destination_names": [],
        "center_latitude": 35.0,
        "center_longitude": 139.0,
        "include_food_types": ["cafe"],
        "food_type": "cafe",
        "candidates": [],
        "destinations": [],
    }


class FakeSearchNearby:
    def __init__(self) -> None:
        self.received_kwargs: dict[str, Any] | None = None

    def search_nearby(
        self,
        center_latitude: float,
        center_longitude: float,
        radius_meters: float,
        **kwargs: Any,
    ) -> list[Destination]:
        self.received_kwargs = {
            "center_latitude": center_latitude,
            "center_longitude": center_longitude,
            "radius_meters": radius_meters,
            **kwargs,
        }
        return [
            _destination("渋谷カフェ", 99),
            _destination("渋谷喫茶", 100),
        ]


class TestSearchNearbyNode:
    def test_run_searches_by_food_type(self) -> None:
        """[正常系] food type で検索する"""
        search_nearby = FakeSearchNearby()
        node = SearchNearbyNode(search_nearby=search_nearby, radius=800)

        result = node.run(_state())

        assert search_nearby.received_kwargs == {
            "center_latitude": 35.0,
            "center_longitude": 139.0,
            "radius_meters": 800,
            "include_food_types": ["cafe"],
            "start_at": None,
            "end_at": None,
            "max_price_level": 2,
        }
        assert [(candidate.rank, candidate.name) for candidate in result["candidates"]] == [
            (1, "渋谷カフェ"),
            (2, "渋谷喫茶"),
        ]
        assert [candidate.place_id for candidate in result["candidates"]] == ["place-id-99", "place-id-100"]
        assert [candidate.image_url for candidate in result["candidates"]] == [
            "https://lh3.googleusercontent.com/photo-99",
            "https://lh3.googleusercontent.com/photo-100",
        ]
