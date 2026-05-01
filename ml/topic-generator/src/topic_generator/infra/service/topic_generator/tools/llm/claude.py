import json
from typing import Any
from typing import TypeVar

from pydantic import BaseModel
from pydantic import ValidationError

from topic_generator.utils.logger import get_logger

logger = get_logger(__name__)
StructuredSchemaT = TypeVar("StructuredSchemaT", bound=BaseModel)


class ClaudeLLM:
    """Claude 系プロバイダーを扱う LLM を提供する"""

    _DEFAULT_PROVIDER = "anthropic"
    _DEFAULT_MODEL = "claude-3-5-sonnet-latest"
    _DEFAULT_MAX_TOKENS = 512
    _DEFAULT_TIMEOUT_SECONDS = 30

    def __init__(
        self,
        *,
        provider: str | None = None,
        model: str | None = None,
        max_tokens: int | None = None,
        timeout_seconds: int | None = None,
    ) -> None:
        """利用する Claude モデル設定を初期化する"""
        self._provider = (provider or self._DEFAULT_PROVIDER).lower()
        self._model_name = model or self._DEFAULT_MODEL
        self._max_tokens = max_tokens if max_tokens is not None else self._DEFAULT_MAX_TOKENS
        self._timeout_seconds = timeout_seconds if timeout_seconds is not None else self._DEFAULT_TIMEOUT_SECONDS

    def build_chat_model(self) -> Any:
        """LangChain の Claude chat model を生成する"""
        try:
            from langchain_anthropic import ChatAnthropic  # noqa: PLC0415
        except ImportError as exc:
            raise ImportError(
                "langchain-anthropic is required for LLM_PROVIDER=anthropic. Run `uv add langchain-anthropic`."
            ) from exc
        return ChatAnthropic(
            model_name=self._model_name,
            max_tokens=self._max_tokens,
            timeout=self._timeout_seconds,
        )

    def _extract_text(self, response: Any) -> str:
        """モデル応答からテキスト本文を抽出する"""
        content = getattr(response, "content", response)
        if isinstance(content, str):
            return content
        if isinstance(content, list):
            fragments: list[str] = []
            for item in content:
                if isinstance(item, str):
                    fragments.append(item)
                    continue
                if isinstance(item, dict) and "text" in item:
                    fragments.append(str(item["text"]))
            return "\n".join(fragment for fragment in fragments if fragment)
        return str(content)

    def invoke(self, prompt: str, **kwargs) -> str:
        """ILLM interface に従ってプレーンテキスト応答を返す"""
        model = self.build_chat_model()
        response = model.invoke(kwargs.get("messages") or [("human", prompt)])
        text = self._extract_text(response)
        logger.info("ClaudeLLM.invoke completed response_length=%s", len(text))
        return text

    def invoke_structured(
        self,
        prompt: str,
        schema: type[StructuredSchemaT],
        **kwargs,
    ) -> StructuredSchemaT:
        """スキーマ付きで構造化応答を生成する"""
        model = self.build_chat_model()
        messages = kwargs.get("messages") or [("human", prompt)]
        try:
            structured_model = model.with_structured_output(schema)
            result = structured_model.invoke(messages)
            logger.info("ClaudeLLM.invoke_structured completed schema=%s", schema.__name__)
            return result
        except (json.JSONDecodeError, ValidationError, ValueError) as exc:
            logger.exception(
                "structured llm response validation failed schema=%s error=%s",
                schema.__name__,
                exc,
            )
            raise RuntimeError(f"failed to generate {schema.__name__}") from exc
