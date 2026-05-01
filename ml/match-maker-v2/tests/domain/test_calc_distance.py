from __future__ import annotations

from math import isclose

from matching.domain.model.calc_distance import CalcDistance
from matching.domain.model.location import Location


class TestHaversineMeters:
    def test_zero_distance_to_self(self) -> None:
        a = Location(latitude=35.0, longitude=139.0)
        assert CalcDistance.haversine_meters(a, a) == 0.0

    def test_symmetric(self) -> None:
        a = Location(latitude=35.6588, longitude=139.7003)
        b = Location(latitude=34.6964, longitude=135.4945)
        assert isclose(
            CalcDistance.haversine_meters(a, b),
            CalcDistance.haversine_meters(b, a),
            rel_tol=1e-12,
        )

    def test_tokyo_to_osaka_within_1pct(self) -> None:
        # 既知の参照値 (大圏距離) はおよそ 396_000 m。
        tokyo = Location(latitude=35.6588, longitude=139.7003)
        osaka = Location(latitude=34.6964, longitude=135.4945)
        d = CalcDistance.haversine_meters(tokyo, osaka)
        assert 392_000 <= d <= 400_000
