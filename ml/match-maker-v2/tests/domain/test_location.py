from __future__ import annotations

import pytest

from matching.domain.model.location import Location


class TestLocationInvariants:
    def test_valid_location_is_constructed(self) -> None:
        loc = Location(latitude=35.6588, longitude=139.7003)
        assert loc.latitude == 35.6588
        assert loc.longitude == 139.7003

    @pytest.mark.parametrize(
        "lat,lng",
        [(91.0, 0.0), (-91.0, 0.0), (0.0, 181.0), (0.0, -181.0)],
    )
    def test_invalid_coords_raise(self, lat: float, lng: float) -> None:
        with pytest.raises(ValueError):
            Location(latitude=lat, longitude=lng)


class TestLocationAverage:
    def test_average_of_two_points(self) -> None:
        a = Location(latitude=10.0, longitude=20.0)
        b = Location(latitude=30.0, longitude=40.0)
        avg = Location.average([a, b])
        assert avg.latitude == 20.0
        assert avg.longitude == 30.0

    def test_average_of_three_points(self) -> None:
        locs = [
            Location(latitude=0.0, longitude=0.0),
            Location(latitude=3.0, longitude=6.0),
            Location(latitude=6.0, longitude=12.0),
        ]
        avg = Location.average(locs)
        assert avg.latitude == 3.0
        assert avg.longitude == 6.0

    def test_empty_raises(self) -> None:
        with pytest.raises(ValueError):
            Location.average([])
