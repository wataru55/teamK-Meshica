from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass

from matching.domain.model.calc_distance import CalcDistance
from matching.domain.model.location import Location


@dataclass(frozen=True, slots=True)
class RegionId:
    value: str

    def __post_init__(self) -> None:
        if not self.value:
            raise ValueError("RegionId must be non-empty")


@dataclass(frozen=True, slots=True)
class Region:
    """円心 + 半径で規定される地域。半径外のユーザーはこの region に所属しない。"""

    region_id: RegionId
    center: Location
    radius_meters: float

    def __post_init__(self) -> None:
        if self.radius_meters <= 0:
            raise ValueError("radius_meters must be positive")

    def contains(self, location: Location) -> bool:
        return CalcDistance.haversine_meters(self.center, location) <= self.radius_meters

    @classmethod
    def from_anchors(
        cls,
        region_id: RegionId,
        anchors: Sequence[Location],
        radius_meters: float,
    ) -> Region:
        """複数拠点の座標の算術平均を円心とする region を構築する。"""
        return cls(
            region_id=region_id,
            center=Location.average(anchors),
            radius_meters=radius_meters,
        )
