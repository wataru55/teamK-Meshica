from typing import Any

import pytest
from pydantic import BaseModel

from topic_generator.infra.service.topic_generator.tools.llm.claude import ClaudeLLM


class ResponseObject:
    def __init__(self, content: Any) -> None:
        self.content = content


class TopicSchema(BaseModel):
    name: str
    rank: int


class FakeStructuredModel:
    def __init__(self, result: BaseModel | Exception) -> None:
        self.received_messages: Any = None
        self._result = result

    def invoke(self, messages: Any) -> BaseModel:
        self.received_messages = messages
        if isinstance(self._result, Exception):
            raise self._result
        return self._result


class FakeChatModel:
    def __init__(
        self,
        *,
        response: Any = "ok",
        structured_result: BaseModel | Exception | None = None,
    ) -> None:
        self.received_messages: Any = None
        self.received_schema: type[BaseModel] | None = None
        self.structured_model: FakeStructuredModel | None = None
        self._response = response
        self._structured_result = structured_result

    def invoke(self, messages: Any) -> Any:
        self.received_messages = messages
        return self._response

    def with_structured_output(self, schema: type[BaseModel]) -> FakeStructuredModel:
        self.received_schema = schema
        result = self._structured_result
        if result is None:
            result = schema(name="普段の仕事", rank=1)
        self.structured_model = FakeStructuredModel(result)
        return self.structured_model


class FakeClaudeLLM(ClaudeLLM):
    def __init__(self, chat_model: FakeChatModel) -> None:
        super().__init__()
        self.chat_model = chat_model

    def build_chat_model(self) -> FakeChatModel:
        return self.chat_model


class TestClaudeLLM:
    def test_invoke_returns_string_content(self) -> None:
        """[正常系] LLMの応答をそのまま返すことができる"""
        chat_model = FakeChatModel(response=ResponseObject("hello"))
        llm = FakeClaudeLLM(chat_model)

        result = llm.invoke("prompt")

        assert result == "hello"
        assert chat_model.received_messages == [("human", "prompt")]

    def test_invoke_joins_text_fragments(self) -> None:
        """[正常系] LLMの応答がlistの場合は結合して返すことができる"""
        chat_model = FakeChatModel(
            response=ResponseObject(
                [
                    {"text": "hello"},
                    {"type": "metadata"},
                    "world",
                ]
            )
        )
        llm = FakeClaudeLLM(chat_model)

        result = llm.invoke("prompt")

        assert result == "hello\nworld"

    def test_invoke_uses_messages_when_provided(self) -> None:
        """[正常系] messagesが指定された場合はpromptより優先して使用する"""
        messages = [("system", "system prompt"), ("human", "hello")]
        chat_model = FakeChatModel(response=ResponseObject("ok"))
        llm = FakeClaudeLLM(chat_model)

        result = llm.invoke("unused prompt", messages=messages)

        assert result == "ok"
        assert chat_model.received_messages == messages

    def test_invoke_structured_returns_schema_instance(self) -> None:
        """[正常系] 構造化出力をPydanticのスキーマとして返すことができる"""
        structured_result = TopicSchema(name="普段の仕事", rank=1)
        chat_model = FakeChatModel(structured_result=structured_result)
        llm = FakeClaudeLLM(chat_model)

        result = llm.invoke_structured("prompt", TopicSchema)

        assert result == structured_result
        assert chat_model.received_schema is TopicSchema
        assert chat_model.structured_model is not None
        assert chat_model.structured_model.received_messages == [("human", "prompt")]

    def test_invoke_structured_wraps_validation_error(self) -> None:
        """[異常系] 構造化出力の検証エラーを RuntimeError に変換できる"""
        try:
            TopicSchema.model_validate({"name": "x", "rank": "invalid"})
        except ValueError as exc:
            validation_error = exc
        chat_model = FakeChatModel(structured_result=validation_error)
        llm = FakeClaudeLLM(chat_model)

        with pytest.raises(RuntimeError, match="failed to generate TopicSchema"):
            llm.invoke_structured("prompt", TopicSchema)
