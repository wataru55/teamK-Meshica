import json
import os
from collections.abc import Sequence
from typing import Any

from dotenv import load_dotenv
from pydantic import BaseModel

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.service import ILLMService
from destination_recommender.infra.logger import get_logger

load_dotenv()

# Environment variables used in this file.
LLM_PROVIDER = os.getenv("LLM_PROVIDER", "anthropic").lower()
LLM_MODEL = os.getenv("LLM_MODEL", "claude-3-5-haiku-latest")
LLM_MAX_TOKENS = int(os.getenv("LLM_MAX_TOKENS", "512"))
LLM_TIMEOUT_SECONDS = int(os.getenv("LLM_TIMEOUT_SECONDS", "30"))

LOGGER = get_logger(__name__)


class DummyLLMService(ILLMService):
    def generate(self, prompt: str, **kwargs) -> str:
        schema = kwargs.get("schema")
        LOGGER.debug(
            "dummy llm generate called schema=%s prompt_length=%d",
            getattr(schema, "__name__", None),
            len(prompt),
        )
        LOGGER.info("dummy llm input prompt=%s", prompt)
        if schema is None:
            LOGGER.info("dummy llm output response=%s", "dummy response")
            return "dummy response"

        if isinstance(schema, type) and issubclass(schema, BaseModel):
            response = self._generate_structured_response(
                schema=schema,
                candidates=kwargs.get("candidates", []),
            )
            LOGGER.info("dummy llm output response=%s", response)
            return response

        LOGGER.info("dummy llm output response=%s", "dummy response")
        return "dummy response"

    def _generate_structured_response(
        self,
        schema: type[BaseModel],
        candidates: Sequence[Destination],
    ) -> str:
        if "Preference" in schema.__name__:
            payload = {
                "include_food_types": ["japanese", "japanese-yakiniku", "steak_house"],
                "reason": "Dummy profile aggregation prefers conversation-friendly restaurants.",
            }
            return json.dumps(payload, ensure_ascii=False)

        if "Ranking" in schema.__name__:
            ranked = [
                {"name": destination.name, "rank": index} for index, destination in enumerate(candidates, start=1)
            ]
            payload = {
                "ranked_destinations": ranked,
                "reason": "Dummy ranking preserves the provider order.",
            }
            return json.dumps(payload, ensure_ascii=False)

        return schema().model_dump_json()


class ClaudeLLMService(ILLMService):
    """LangChain chat model wrapper around Claude-compatible providers."""

    def __init__(
        self,
        *,
        provider: str | None = None,
        model: str | None = None,
        max_tokens: int | None = None,
        timeout_seconds: int | None = None,
    ) -> None:
        self._provider = (provider or LLM_PROVIDER).lower()
        self._model_name = model or LLM_MODEL
        self._max_tokens = max_tokens if max_tokens is not None else LLM_MAX_TOKENS
        self._timeout_seconds = timeout_seconds if timeout_seconds is not None else LLM_TIMEOUT_SECONDS
        self._model: Any | None = None
        LOGGER.info(
            "configured llm service provider=%s model=%s max_tokens=%d timeout_seconds=%d",
            self._provider,
            self._model_name,
            self._max_tokens,
            self._timeout_seconds,
        )

    def generate(self, prompt: str, **kwargs) -> str:
        model = self._get_model()
        schema = kwargs.get("schema")
        messages = kwargs.get("messages") or [("human", prompt)]
        LOGGER.debug(
            "llm generate called provider=%s model=%s schema=%s message_count=%d",
            self._provider,
            self._model_name,
            getattr(schema, "__name__", None),
            len(messages),
        )
        LOGGER.info("llm input prompt=%s", prompt)
        LOGGER.info("llm input messages=%s", self._serialize_log_payload(messages))

        if schema is not None:
            structured_model = model.with_structured_output(schema)
            result = structured_model.invoke(messages)
            serialized_result = self._serialize_structured_result(result)
            LOGGER.info("llm output response=%s", serialized_result)
            return serialized_result

        response = model.invoke(messages)
        response_text = self._extract_text(response)
        LOGGER.info("llm output response=%s", response_text)
        return response_text

    def _get_model(self) -> Any:
        if self._model is not None:
            return self._model

        if self._provider == "anthropic":
            try:
                from langchain_anthropic import ChatAnthropic
            except ImportError as exc:
                raise ImportError(
                    "langchain-anthropic is required for LLM_PROVIDER=anthropic. Run `uv add langchain-anthropic`."
                ) from exc

            kwargs: dict[str, Any] = {
                "model": self._model_name,
                "max_tokens": self._max_tokens,
                "timeout": self._timeout_seconds,
            }

            LOGGER.info(
                "initializing anthropic chat model model=%s",
                self._model_name,
            )
            self._model = ChatAnthropic(
                **kwargs,
            )
            return self._model

        raise ValueError(f"unsupported LLM provider: {self._provider}")

    def _serialize_structured_result(self, result: Any) -> str:
        if isinstance(result, BaseModel):
            return result.model_dump_json()
        if isinstance(result, dict):
            return json.dumps(result, ensure_ascii=False)
        if isinstance(result, str):
            return result
        if hasattr(result, "model_dump"):
            return json.dumps(result.model_dump(), ensure_ascii=False)
        raise TypeError(f"unsupported structured result type: {type(result)!r}")

    def _extract_text(self, response: Any) -> str:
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

    def _serialize_log_payload(self, payload: Any) -> str:
        if isinstance(payload, str):
            return payload
        try:
            return json.dumps(payload, ensure_ascii=False, default=str)
        except TypeError:
            return str(payload)
