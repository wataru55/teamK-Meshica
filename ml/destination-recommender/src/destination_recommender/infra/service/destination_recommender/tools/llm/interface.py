from typing import Protocol

from pydantic import BaseModel


class ILLM(Protocol):
    def invoke(self, prompt: str, **kwargs) -> str:
        raise NotImplementedError

    def invoke_structured(self, prompt: str, schema: type[BaseModel], **kwargs) -> BaseModel:
        raise NotImplementedError
