from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.nodes import ExcludedDestinationFilterNode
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
        place_id=f"place-id-{rank}",
    )


def _state(candidates: list[Destination], excluded_destination_names: list[str]) -> SearchNearbyDestinationState:
    return {
        "party_id": "party-1",
        "users": [User(id="user-1", bio="ラーメンが好き", latitude=35.0, longitude=139.0)],
        "start_at": None,
        "end_at": None,
        "price_level": None,
        "max_destination_count": None,
        "excluded_destination_names": excluded_destination_names,
        "center_latitude": 35.0,
        "center_longitude": 139.0,
        "include_food_types": [],
        "food_type": None,
        "candidates": candidates,
        "destinations": [],
    }


class TestExcludedDestinationFilterNode:
    def test_run_removes_excluded_destination_names(self) -> None:
        """[正常系] 除外店を取り除く"""
        node = ExcludedDestinationFilterNode()

        result = node.run(
            _state(
                candidates=[
                    _destination("渋谷ラーメン", 1),
                    _destination("渋谷カフェ", 2),
                    _destination("渋谷寿司", 3),
                ],
                excluded_destination_names=[" 渋谷ラーメン ", "渋谷寿司"],
            )
        )

        assert [(candidate.rank, candidate.name) for candidate in _unwrap_candidates(result)] == [
            (1, "渋谷カフェ"),
        ]
        assert [candidate.place_id for candidate in _unwrap_candidates(result)] == ["place-id-2"]

    def test_run_removes_excluded_place_ids(self) -> None:
        """[正常系] 除外Place IDを取り除く"""
        node = ExcludedDestinationFilterNode()

        result = node.run(
            _state(
                candidates=[
                    _destination("渋谷ラーメン", 1),
                    _destination("渋谷カフェ", 2),
                    _destination("渋谷寿司", 3),
                ],
                excluded_destination_names=[" place-id-1 ", "place-id-3"],
            )
        )

        assert [(candidate.rank, candidate.name) for candidate in _unwrap_candidates(result)] == [
            (1, "渋谷カフェ"),
        ]
        assert [candidate.place_id for candidate in _unwrap_candidates(result)] == ["place-id-2"]

    def test_run_keeps_candidates_when_excluded_destination_names_are_empty(self) -> None:
        """[正常系] 除外なしなら候補を保つ"""
        candidates = [_destination("渋谷カフェ", 1)]
        node = ExcludedDestinationFilterNode()

        result = node.run(_state(candidates=candidates, excluded_destination_names=[]))

        assert _unwrap_candidates(result) is candidates
