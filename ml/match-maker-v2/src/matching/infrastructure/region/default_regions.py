from __future__ import annotations

from matching.domain.model.location import Location
from matching.domain.model.region import Region
from matching.domain.model.region import RegionId

TOKYO_ABEMA_TOWERS = Location(latitude=35.6595, longitude=139.6989)
TOKYO_SHIBUYA_SCRAMBLE_SQUARE = Location(latitude=35.6580, longitude=139.7016)

OSAKA_ANCHOR = Location(latitude=34.6964, longitude=135.4945)
NAGOYA_ANCHOR = Location(latitude=35.1759, longitude=136.9234)
FUKUOKA_ANCHOR = Location(latitude=33.5879, longitude=130.4015)

SAN_FRANCISCO_ANCHOR = Location(latitude=37.7888, longitude=-122.4019)
GUAM_ANCHOR = Location(latitude=13.5021, longitude=144.7990)
HO_CHI_MINH_ANCHOR = Location(latitude=10.7787, longitude=106.6918)


def build_default_regions(radius_meters: float) -> list[Region]:
    """拠点定数を集約し、共通の `radius_meters` で region 群を構築する。"""
    return [
        Region.from_anchors(
            region_id=RegionId("tokyo"),
            anchors=[TOKYO_ABEMA_TOWERS, TOKYO_SHIBUYA_SCRAMBLE_SQUARE],
            radius_meters=radius_meters,
        ),
        Region(region_id=RegionId("osaka"), center=OSAKA_ANCHOR, radius_meters=radius_meters),
        Region(region_id=RegionId("nagoya"), center=NAGOYA_ANCHOR, radius_meters=radius_meters),
        Region(region_id=RegionId("fukuoka"), center=FUKUOKA_ANCHOR, radius_meters=radius_meters),
        Region(
            region_id=RegionId("san-francisco"),
            center=SAN_FRANCISCO_ANCHOR,
            radius_meters=radius_meters,
        ),
        Region(region_id=RegionId("guam"), center=GUAM_ANCHOR, radius_meters=radius_meters),
        Region(
            region_id=RegionId("ho-chi-minh"),
            center=HO_CHI_MINH_ANCHOR,
            radius_meters=radius_meters,
        ),
    ]
