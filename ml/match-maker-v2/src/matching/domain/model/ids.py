from __future__ import annotations

from collections.abc import Iterator
from collections.abc import Sequence
from dataclasses import dataclass

from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class Party:
    """マッチングの 1 件のグループ。"""

    members: tuple[UserId, ...]

    def __post_init__(self) -> None:
        if not self.members:
            raise ValueError("Party must have at least one member")

    def __len__(self) -> int:
        return len(self.members)

    def __iter__(self) -> Iterator[UserId]:
        return iter(self.members)

    @classmethod
    def from_user_ids(cls, uids: Sequence[UserId]) -> Party:
        return cls(members=tuple(uids))
