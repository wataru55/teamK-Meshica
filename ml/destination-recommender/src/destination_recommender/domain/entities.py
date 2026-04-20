from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class User:
    id: str
    bio: str
    latitude: float
    longitude: float


@dataclass(frozen=True, slots=True)
class Party:
    id: str
    users: list[User]


@dataclass(frozen=True, slots=True)
class Destination:
    rank: int
    name: str
    latitude: float
    longitude: float
    url: str
