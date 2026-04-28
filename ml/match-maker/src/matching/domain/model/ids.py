from __future__ import annotations

from collections.abc import Iterator
from collections.abc import Sequence
from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class UserId:
    value: str

    def __post_init__(self) -> None:
        if not self.value:
            raise ValueError("UserId must be non-empty")


@dataclass(frozen=True, slots=True)
class BuddyId:
    value: str

    def __post_init__(self) -> None:
        if not self.value:
            raise ValueError("BuddyId must be non-empty")


@dataclass(frozen=True, slots=True)
class DepartmentId:
    value: str

    def __post_init__(self) -> None:
        if not self.value:
            raise ValueError("DepartmentId must be non-empty")


@dataclass(frozen=True, slots=True)
class TagId:
    value: str

    def __post_init__(self) -> None:
        if not self.value:
            raise ValueError("TagId must be non-empty")


@dataclass(frozen=True, slots=True)
class Party:
    """マッチングの1件のグループ。メンバーは ``UserId.value`` 昇順で正規化して持つ。"""

    members: tuple[UserId, ...]

    def __post_init__(self) -> None:
        if not self.members:
            raise ValueError("Party must have at least one member")
        for i, uid in enumerate(self.members):
            if i > 0 and self.members[i - 1].value >= uid.value:
                raise ValueError("Party.members must be sorted by UserId.value in ascending order")

    def __len__(self) -> int:
        return len(self.members)

    def __iter__(self) -> Iterator[UserId]:
        return iter(self.members)

    @classmethod
    def from_user_ids(cls, uids: Sequence[UserId]) -> Party:
        return cls(
            members=tuple(sorted(uids, key=lambda u: u.value)),
        )
