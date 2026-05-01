from __future__ import annotations

from collections.abc import Mapping
from dataclasses import dataclass
from dataclasses import field
from datetime import datetime

from matching.domain.model.location import Location
from matching.domain.model.past_encounter import PastEncounter
from matching.domain.model.region import RegionId
from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class User:
    """マッチング 1 ユーザー分の入力データ。"""

    user_id: UserId
    location: Location | None
    region_id: RegionId | None = None
    encounters_with: Mapping[UserId, tuple[datetime, ...]] = field(default_factory=dict)

    def past_encounters_with(self, peer: UserId) -> tuple[PastEncounter, ...]:
        """`peer` との過去 encounter を `PastEncounter` の tuple で返す。0 件なら空 tuple。"""
        timestamps = self.encounters_with.get(peer, ())
        return tuple(PastEncounter(peer=peer, occurred_at=ts) for ts in timestamps)
