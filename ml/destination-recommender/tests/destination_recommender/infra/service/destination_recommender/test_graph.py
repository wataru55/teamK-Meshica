from typing import Any

from pydantic import BaseModel

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender import DestinationRecommenderService
from destination_recommender.infra.service.destination_recommender.nodes import DestinationRanking
from destination_recommender.infra.service.destination_recommender.nodes import DestinationTypeSelection
from destination_recommender.infra.service.destination_recommender.nodes import RankedDestination


def _destination(name: str, rank: int) -> Destination:
    return Destination(
        rank=rank,
        name=name,
        latitude=35.0 + rank / 1000,
        longitude=139.0 + rank / 1000,
        url=f"https://example.com/{rank}",
        opening_hours=None,
        rating=4.0,
        rating_count=100,
        review="review",
        place_id=f"place-id-{rank}",
        photo_name=f"places/place-id-{rank}/photos/photo-{rank}",
    )


class FakeSearchNearby:
    def __init__(self) -> None:
        self.received_include_food_types: list[list[str | None]] = []
        self.received_photo_names: list[str] = []

    def search_nearby(
        self,
        center_latitude: float,
        center_longitude: float,
        radius_meters: float,
        **kwargs: Any,
    ) -> list[Destination]:
        self.received_include_food_types.append(kwargs.get("include_food_types", []))
        return [
            _destination("渋谷ラーメン", 1),
            _destination("渋谷カフェ", 2),
            _destination("渋谷寿司", 3),
        ]

    def resolve_photo_url(self, photo_name: str) -> str:
        self.received_photo_names.append(photo_name)
        return f"https://lh3.googleusercontent.com/{photo_name.split('/')[-1]}"


class FakeLLM:
    def __init__(self) -> None:
        self.received_prompts: list[str] = []
        self.received_kwargs: list[dict[str, Any]] = []

    def invoke(self, prompt: str, **kwargs: Any) -> str:
        self.received_prompts.append(prompt)
        self.received_kwargs.append(kwargs)
        return prompt

    def invoke_structured(
        self,
        prompt: str,
        schema: type[BaseModel],
        **kwargs: Any,
    ) -> BaseModel:
        self.received_prompts.append(prompt)
        self.received_kwargs.append(kwargs)
        if schema is DestinationTypeSelection:
            return DestinationTypeSelection(
                include_food_types=[
                    "ramen_restaurant",
                    "cafe",
                    "sushi_restaurant",
                ],
                reason="test",
            )
        if schema is DestinationRanking:
            candidate_names = [candidate.name for candidate in kwargs["candidates"]]
            return DestinationRanking(
                ranked_destinations=[
                    RankedDestination(name=name, rank=rank) for rank, name in enumerate(candidate_names, start=1)
                ],
                reason="test",
            )
        raise AssertionError(f"unexpected schema: {schema}")


class TestDestinationRecommenderService:
    def test_recommend_excludes_destinations_after_search_nearby(self) -> None:
        """[正常系] 検索後に除外店を取り除く"""
        search_nearby = FakeSearchNearby()
        llm = FakeLLM()
        service = DestinationRecommenderService(
            search_nearby_destination_tool=search_nearby,
            llm=llm,
            radius=800,
        )

        destinations = service.recommend(
            party_id="party-1",
            users=[User(id="user-1", bio="ラーメンが好き", latitude=35.0, longitude=139.0)],
            excluded_destination_names=["渋谷ラーメン"],
        )

        assert [destination.name for destination in destinations] == ["渋谷カフェ", "渋谷寿司"]
        assert all(destination.name != "渋谷ラーメン" for destination in destinations)
        assert search_nearby.received_include_food_types == [
            ["ramen_restaurant"],
            ["cafe"],
            ["sushi_restaurant"],
        ]
        assert [destination.image_url for destination in destinations] == [
            "https://lh3.googleusercontent.com/photo-2",
            "https://lh3.googleusercontent.com/photo-3",
        ]
        assert search_nearby.received_photo_names == [
            "places/place-id-2/photos/photo-2",
            "places/place-id-3/photos/photo-3",
        ]
        assert llm.received_kwargs[0]["excluded_destination_names"] == ["渋谷ラーメン"]
