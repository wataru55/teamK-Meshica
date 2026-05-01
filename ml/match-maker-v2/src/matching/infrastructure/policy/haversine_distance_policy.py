from __future__ import annotations

from matching.domain.model.atom import Atom
from matching.domain.model.calc_distance import CalcDistance
from matching.domain.service.distance_policy import DistancePolicy


class HaversineDistancePolicy(DistancePolicy):
    def distance_meters(self, a: Atom, b: Atom) -> float:
        return CalcDistance.haversine_meters(a.representative_location, b.representative_location)
