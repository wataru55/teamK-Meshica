from __future__ import annotations

import pytest

from matching.domain.model.location import Location
from matching.domain.model.region import Region
from matching.domain.model.region import RegionId


class TestRegionId:
    def test_empty_value_raises(self) -> None:
        with pytest.raises(ValueError):
            RegionId("")


class TestRegion:
    def test_invalid_radius_raises(self) -> None:
        with pytest.raises(ValueError):
            Region(
                region_id=RegionId("tokyo"),
                center=Location(latitude=35.0, longitude=139.0),
                radius_meters=0,
            )

    def test_contains_within_radius(self) -> None:
        center = Location(latitude=35.0, longitude=139.0)
        region = Region(region_id=RegionId("tokyo"), center=center, radius_meters=10_000.0)
        assert region.contains(center) is True
        # 同じ緯度経度に居れば距離 0、含まれる
        assert region.contains(Location(latitude=35.0001, longitude=139.0001)) is True

    def test_does_not_contain_outside_radius(self) -> None:
        center = Location(latitude=35.0, longitude=139.0)
        region = Region(region_id=RegionId("tokyo"), center=center, radius_meters=1_000.0)
        far = Location(latitude=34.0, longitude=139.0)
        assert region.contains(far) is False


class TestRegionFromAnchors:
    def test_average_of_two_anchors(self) -> None:
        anchors = [
            Location(latitude=35.6595, longitude=139.6989),
            Location(latitude=35.6580, longitude=139.7016),
        ]
        region = Region.from_anchors(
            region_id=RegionId("tokyo"),
            anchors=anchors,
            radius_meters=15_000.0,
        )
        assert region.center.latitude == pytest.approx(35.65875)
        assert region.center.longitude == pytest.approx(139.70025)
        assert region.radius_meters == 15_000.0

    def test_empty_anchors_raises(self) -> None:
        with pytest.raises(ValueError):
            Region.from_anchors(
                region_id=RegionId("empty"),
                anchors=[],
                radius_meters=15_000.0,
            )
