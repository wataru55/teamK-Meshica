from typing import Any

from pydantic import BaseModel

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.nodes import DestinationRankerNode
from destination_recommender.infra.service.destination_recommender.nodes import DestinationRanking
from destination_recommender.infra.service.destination_recommender.nodes import RankedDestination
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState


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
        image_url=f"https://lh3.googleusercontent.com/photo-{rank}",
    )


def _state(candidates: list[Destination], max_destination_count: int | None = None) -> SearchNearbyDestinationState:
    return {
        "party_id": "party-1",
        "users": [User(id="user-1", bio="静かな店が好き", latitude=35.0, longitude=139.0)],
        "start_at": None,
        "end_at": None,
        "price_level": None,
        "max_destination_count": max_destination_count,
        "excluded_destination_names": [],
        "center_latitude": 35.0,
        "center_longitude": 139.0,
        "include_food_types": [],
        "food_type": None,
        "candidates": candidates,
        "destinations": [],
    }


class FakeLLM:
    def __init__(self, ranking: DestinationRanking | Exception) -> None:
        self.received_prompt: str | None = None
        self.received_kwargs: dict[str, Any] | None = None
        self._ranking = ranking

    def invoke(self, prompt: str, **kwargs: Any) -> str:
        self.received_prompt = prompt
        self.received_kwargs = kwargs
        return prompt

    def invoke_structured(
        self,
        prompt: str,
        schema: type[BaseModel],
        **kwargs: Any,
    ) -> BaseModel:
        self.received_prompt = prompt
        self.received_kwargs = kwargs
        if isinstance(self._ranking, Exception):
            raise self._ranking
        return self._ranking


class TestDestinationRankerNode:
    def test_run_applies_llm_ranking(self) -> None:
        """[正常系] LLM の順位を反映する"""
        llm = FakeLLM(
            DestinationRanking(
                ranked_destinations=[
                    RankedDestination(name="渋谷喫茶", rank=1),
                    RankedDestination(name="渋谷カフェ", rank=2),
                ],
                reason="test",
            )
        )
        node = DestinationRankerNode(llm=llm)

        result = node.run(
            _state(
                [
                    _destination("渋谷カフェ", 1),
                    _destination("渋谷喫茶", 2),
                    _destination("渋谷定食", 3),
                ],
                max_destination_count=2,
            )
        )

        assert [(destination.rank, destination.name) for destination in result["destinations"]] == [
            (1, "渋谷喫茶"),
            (2, "渋谷カフェ"),
        ]
        assert [destination.place_id for destination in result["destinations"]] == ["place-id-2", "place-id-1"]
        assert [destination.image_url for destination in result["destinations"]] == [
            "https://lh3.googleusercontent.com/photo-2",
            "https://lh3.googleusercontent.com/photo-1",
        ]
        assert [destination.photo_name for destination in result["destinations"]] == [
            "",
            "",
        ]
        assert llm.received_prompt is not None
        assert "渋谷カフェ" in llm.received_prompt
        assert llm.received_kwargs is not None
        assert [candidate.name for candidate in llm.received_kwargs["candidates"]] == [
            "渋谷カフェ",
            "渋谷喫茶",
            "渋谷定食",
        ]

    def test_run_uses_search_order_when_llm_fails(self) -> None:
        """[正常系] LLM 失敗時は検索順を使う"""
        node = DestinationRankerNode(llm=FakeLLM(RuntimeError("llm failed")))

        result = node.run(
            _state(
                [
                    _destination("渋谷カフェ", 1),
                    _destination("渋谷喫茶", 2),
                ]
            )
        )

        assert [(destination.rank, destination.name) for destination in result["destinations"]] == [
            (1, "渋谷カフェ"),
            (2, "渋谷喫茶"),
        ]
        assert [destination.place_id for destination in result["destinations"]] == ["place-id-1", "place-id-2"]
