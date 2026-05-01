from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class Location:
    latitude: float
    longitude: float

    def __post_init__(self) -> None:
        if not -90.0 <= self.latitude <= 90.0:
            raise ValueError(f"latitude must be in [-90, 90], got {self.latitude}")
        if not -180.0 <= self.longitude <= 180.0:
            raise ValueError(f"longitude must be in [-180, 180], got {self.longitude}")

    @classmethod
    def average(cls, locations: Sequence[Location]) -> Location:
        """与えられた地点の緯度・経度それぞれの算術平均を返す。"""
        if not locations:
            raise ValueError("Location.average requires at least one location")
        n = len(locations)
        return cls(
            latitude=sum(loc.latitude for loc in locations) / n,
            longitude=sum(loc.longitude for loc in locations) / n,
        )
