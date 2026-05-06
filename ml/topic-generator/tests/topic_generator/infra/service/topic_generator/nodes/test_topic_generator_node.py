from typing import Any

from pydantic import BaseModel

from topic_generator.domain.entities import Bio
from topic_generator.infra.service.topic_generator.nodes.topic_generator_node import GeneratedTopic
from topic_generator.infra.service.topic_generator.nodes.topic_generator_node import GeneratedTopics
from topic_generator.infra.service.topic_generator.nodes.topic_generator_node import TopicGeneratorNode


class FakeLLM:
    def __init__(self, response: GeneratedTopics) -> None:
        self.received_prompt: str | None = None
        self.received_schema: type[BaseModel] | None = None
        self._response = response

    def invoke(self, prompt: str, **kwargs: Any) -> str:
        self.received_prompt = prompt
        return prompt

    def invoke_structured(
        self,
        prompt: str,
        schema: type[BaseModel],
        **kwargs: Any,
    ) -> BaseModel:
        self.received_prompt = prompt
        self.received_schema = schema
        return self._response


class FailingLLM:
    def invoke(self, prompt: str, **kwargs: Any) -> str:
        raise RuntimeError("llm failed")

    def invoke_structured(
        self,
        prompt: str,
        schema: type[BaseModel],
        **kwargs: Any,
    ) -> BaseModel:
        raise RuntimeError("llm failed")


class TestTopicGeneratorNode:
    def test_run_generates_topics_from_llm_output(self) -> None:
        """[正常系] LLMの構造化出力からトピックを生成できる"""
        llm = FakeLLM(
            GeneratedTopics(
                topics=[
                    GeneratedTopic(rank=2, name="最近のランチ"),
                    GeneratedTopic(rank=1, name="普段の仕事"),
                ],
                reason="test",
            )
        )
        node = TopicGeneratorNode(llm=llm)

        result = node.run(
            {
                "bios": [Bio(text="生成AIに関心があります"), Bio(text="ランチ開拓が好きです")],
                "topic_count": 2,
                "topics": [],
            }
        )

        assert [(topic.rank, topic.name) for topic in result["topics"]] == [
            (1, "普段の仕事"),
            (2, "最近のランチ"),
        ]
        assert llm.received_schema is GeneratedTopics
        assert llm.received_prompt is not None
        assert "2件生成してください" in llm.received_prompt
        assert "- 生成AIに関心があります" in llm.received_prompt
        assert "- ランチ開拓が好きです" in llm.received_prompt

    def test_run_uses_no_bio_marker_when_bios_are_empty(self) -> None:
        """[正常系] bios が空の場合はプロフィールなしのプロンプトを生成できる"""
        llm = FakeLLM(
            GeneratedTopics(
                topics=[GeneratedTopic(rank=1, name="普段の仕事")],
                reason="test",
            )
        )
        node = TopicGeneratorNode(llm=llm)

        result = node.run({"bios": [], "topic_count": 1, "topics": []})

        assert result["topics"][0].name == "普段の仕事"
        assert llm.received_prompt is not None
        assert "- プロフィールなし" in llm.received_prompt

    def test_run_returns_fallback_topics_when_llm_fails(self, monkeypatch: Any) -> None:
        """[正常系] LLMが失敗した場合はフォールバックトピックを返すことができる"""
        selected_topic_names = [
            "今年買ってよかったものは？",
            "最近行ってよかった飲食店は？",
            "旅行してみたい場所は？",
            "最近ハマっていることは？",
            "仕事中のちょっとした息抜きは？",
        ]

        def fake_sample(population: tuple[str, ...], k: int) -> list[str]:
            assert len(population) == 20
            assert k == 5
            return selected_topic_names

        monkeypatch.setattr(
            "topic_generator.infra.service.topic_generator.nodes.topic_generator_node.random.sample",
            fake_sample,
        )
        node = TopicGeneratorNode(llm=FailingLLM())

        result = node.run({"bios": [Bio(text="生成AIに関心があります")], "topic_count": 5, "topics": []})

        assert [(topic.rank, topic.name) for topic in result["topics"]] == [
            (1, "今年買ってよかったものは？"),
            (2, "最近行ってよかった飲食店は？"),
            (3, "旅行してみたい場所は？"),
            (4, "最近ハマっていることは？"),
            (5, "仕事中のちょっとした息抜きは？"),
        ]

    def test_run_falls_back_when_llm_returns_fewer_topics_than_requested(self, monkeypatch: Any) -> None:
        """[正常系] LLMの返却件数が不足した場合は指定件数のfallback topicsを返す"""
        selected_topic_names = [
            "最近おすすめしたい本や記事は？",
            "チームでやってみたい取り組みは？",
        ]

        def fake_sample(population: tuple[str, ...], k: int) -> list[str]:
            assert len(population) == 20
            assert k == 2
            return selected_topic_names

        monkeypatch.setattr(
            "topic_generator.infra.service.topic_generator.nodes.topic_generator_node.random.sample",
            fake_sample,
        )
        llm = FakeLLM(
            GeneratedTopics(
                topics=[GeneratedTopic(rank=1, name="普段の仕事")],
                reason="test",
            )
        )
        node = TopicGeneratorNode(llm=llm)

        result = node.run({"bios": [Bio(text="生成AIに関心があります")], "topic_count": 2, "topics": []})

        assert [(topic.rank, topic.name) for topic in result["topics"]] == [
            (1, "最近おすすめしたい本や記事は？"),
            (2, "チームでやってみたい取り組みは？"),
        ]
