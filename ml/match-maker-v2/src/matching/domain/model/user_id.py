from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class UserId:
    """PastEncounterと相関関係しないようにするために独立moduleに置く。"""

    value: str

    def __post_init__(self) -> None:
        if not self.value:
            raise ValueError("UserId must be non-empty")
