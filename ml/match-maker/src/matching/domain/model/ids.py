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
