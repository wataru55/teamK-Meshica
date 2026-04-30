from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.nodes import DestinationCandidatesDedupeNode
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState


def _unwrap_candidates(result: SearchNearbyDestinationState) -> list[Destination]:
    candidates = result["candidates"]
    return getattr(candidates, "value", candidates)


def _destination(name: str, rank: int) -> Destination:
    return Destination(
        rank=rank,
        name=name,
        latitude=35.0,
        longitude=139.0,
        url=f"https://example.com/{rank}",
        opening_hours=None,
        rating=None,
        rating_count=None,
        review=None,
    )


def _state(candidates: list[Destination]) -> SearchNearbyDestinationState:
    return {
        "party_id": "party-1",
        "users": [User(id="user-1", bio="bio", latitude=35.0, longitude=139.0)],
        "start_at": None,
        "end_at": None,
        "price_level": None,
        "max_destination_count": None,
        "excluded_destination_names": [],
        "center_latitude": 35.0,
        "center_longitude": 139.0,
        "include_food_types": [],
        "food_type": None,
        "candidates": candidates,
        "destinations": [],
    }


class TestDestinationCandidatesDedupeNode:
    def test_run_keeps_first_destination_name(self) -> None:
        """[正常系] 同じ店名は先頭だけ残す"""
        node = DestinationCandidatesDedupeNode()

        result = node.run(
            _state(
                [
                    _destination("渋谷カフェ", 1),
                    _destination("渋谷ラーメン", 2),
                    _destination("渋谷カフェ", 3),
                ]
            )
        )

        assert [(candidate.rank, candidate.name) for candidate in _unwrap_candidates(result)] == [
            (1, "渋谷カフェ"),
            (2, "渋谷ラーメン"),
        ]
