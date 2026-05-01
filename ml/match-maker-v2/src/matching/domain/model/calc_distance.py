from __future__ import annotations

from math import asin
from math import cos
from math import radians
from math import sin
from math import sqrt

from matching.domain.model.location import Location

_EARTH_RADIUS_METERS: float = 6_371_008.8


class CalcDistance:
    """2 点間の距離を計算する"""

    @staticmethod
    def haversine_meters(a: Location, b: Location) -> float:
        """2 点間の球面距離 (Haversine formula、メートル)。"""
        lat1 = radians(a.latitude)
        lat2 = radians(b.latitude)
        dlat = lat2 - lat1
        dlon = radians(b.longitude - a.longitude)
        h = sin(dlat / 2) ** 2 + cos(lat1) * cos(lat2) * sin(dlon / 2) ** 2
        return 2 * _EARTH_RADIUS_METERS * asin(sqrt(h))
