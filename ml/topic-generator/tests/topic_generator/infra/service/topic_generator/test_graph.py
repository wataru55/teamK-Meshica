from typing import Any

from pydantic import BaseModel

from topic_generator.domain.entities import Bio
from topic_generator.infra.service.topic_generator import GeneratedTopic
from topic_generator.infra.service.topic_generator import GeneratedTopics
from topic_generator.infra.service.topic_generator import TopicGeneratorService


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


class TestTopicGeneratorService:
    def test_generates_topics_from_llm_output(self) -> None:
        """[正常系] LLM の構造化出力から topics を生成できる"""
        llm = FakeLLM(
            GeneratedTopics(
                topics=[
                    GeneratedTopic(rank=2, name="最近行ってよかった飲食店は？"),
                    GeneratedTopic(rank=1, name="普段はどのようなお仕事を"),
                ],
                reason="test",
            )
        )
        service = TopicGeneratorService(llm=llm)

        topics = service.generate_topic([Bio(text="生成AIに関心があります"), Bio(text="ランチ開拓が好きです")], 2)

        assert [(topic.rank, topic.name) for topic in topics] == [
            (1, "普段はどのようなお仕事を"),
            (2, "最近行ってよかった飲食店は？"),
        ]
        assert llm.received_schema is GeneratedTopics
        assert llm.received_prompt is not None
        assert "- 生成AIに関心があります" in llm.received_prompt
        assert "- ランチ開拓が好きです" in llm.received_prompt

    def test_returns_fallback_topics_when_llm_fails(self) -> None:
        """[正常系] LLM が失敗した場合は fallback topics を返すことができる"""
        service = TopicGeneratorService(llm=FailingLLM())

        topics = service.generate_topic([Bio(text="生成AIに関心があります")], 4)

        assert [(topic.rank, topic.name) for topic in topics] == [
            (1, "普段はどのようなお仕事をしていますか？"),
            (2, "最近行ってよかった飲食店は？"),
            (3, "おすすめの生成AI活用法を教えて！"),
            (4, "最近ハマっていることは？"),
        ]
