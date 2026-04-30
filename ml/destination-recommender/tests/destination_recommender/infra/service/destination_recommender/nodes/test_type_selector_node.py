from typing import Any

from pydantic import BaseModel

from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.nodes import DestinationTypeSelection
from destination_recommender.infra.service.destination_recommender.nodes import DestinationTypeSelectorNode


class FakeLLM:
    def __init__(self) -> None:
        self.received_prompt: str | None = None
        self.received_kwargs: dict[str, Any] | None = None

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
        return DestinationTypeSelection(
            include_food_types=[
                "cafe",
                "japanese_restaurant",
                "sushi_restaurant",
            ],
            reason="test",
        )


class TestDestinationTypeSelectorNode:
    def test_generate_includes_excluded_destination_guidance_in_prompt(self) -> None:
        """[正常系] 除外ジャンルを強く避ける"""
        llm = FakeLLM()
        node = DestinationTypeSelectorNode(llm=llm)

        result = node.generate(
            [User(id="user-1", bio="カフェでゆっくり話したい", latitude=35.0, longitude=139.0)],
            excluded_destination_names=["渋谷ラーメン", "焼肉 太郎"],
        )

        assert result.include_food_types == [
            "cafe",
            "japanese_restaurant",
            "sushi_restaurant",
        ]
        assert llm.received_prompt is not None
        assert "Excluded destination names:" in llm.received_prompt
        assert "- 渋谷ラーメン" in llm.received_prompt
        assert "- 焼肉 太郎" in llm.received_prompt
        assert "NEVER choose matching food type IDs" in llm.received_prompt
        assert "must take priority over user bios" in llm.received_prompt
        assert "even when some users seem to prefer the inferred genre" in llm.received_prompt
        assert "surprising but still plausible alternative food type IDs" in llm.received_prompt
        assert llm.received_kwargs is not None
        assert llm.received_kwargs["excluded_destination_names"] == ["渋谷ラーメン", "焼肉 太郎"]
