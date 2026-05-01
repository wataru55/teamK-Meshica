from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class Bio:
    """プロフィール文"""

    text: str

    def __post_init__(self) -> None:
        if not self.text:
            raise ValueError("Bio text must be non-empty")


@dataclass(frozen=True, slots=True)
class Topic:
    """トピック"""

    rank: int
    name: str

    def __post_init__(self) -> None:
        if not self.name:
            raise ValueError("Topic name must be non-empty")
        if self.rank < 0:
            raise ValueError("Topic rank must be non-negative")
