from typing import Any
from typing import Protocol
from typing import TypeVar

from pydantic import BaseModel

StructuredSchemaT = TypeVar("StructuredSchemaT", bound=BaseModel)


class ILLM(Protocol):
    def invoke(self, prompt: str, **kwargs: Any) -> str:
        raise NotImplementedError

    def invoke_structured(
        self,
        prompt: str,
        schema: type[StructuredSchemaT],
        **kwargs: Any,
    ) -> StructuredSchemaT:
        raise NotImplementedError
