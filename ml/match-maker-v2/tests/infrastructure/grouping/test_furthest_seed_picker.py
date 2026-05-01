from __future__ import annotations

import pytest

from matching.domain.model.atom import Atom
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.infrastructure.grouping._furthest_seed_picker import FurthestSeedPicker
from matching.infrastructure.grouping._pairwise_distance_matrix import PairwiseDistanceMatrix
from matching.infrastructure.policy.haversine_distance_policy import HaversineDistancePolicy


def _atom(uid: str, lat: float, lng: float) -> Atom:
    return Atom.from_single(User(user_id=UserId(uid), location=Location(latitude=lat, longitude=lng)))


class TestFurthestSeedPicker:
    def test_empty_available_raises(self) -> None:
        picker = FurthestSeedPicker()
        atoms = [_atom("u1", 0.0, 0.0)]
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        with pytest.raises(ValueError):
            picker.pick(set(), matrix)

    def test_single_atom_returns_itself(self) -> None:
        picker = FurthestSeedPicker()
        atoms = [_atom("u1", 0.0, 0.0)]
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        assert picker.pick({0}, matrix) == 0

    def test_picks_most_isolated_atom(self) -> None:
        # u1, u2, u3 が密集、u4 が遠方 -> seed = u4
        atoms = [
            _atom("u1", 0.0, 0.0),
            _atom("u2", 0.0001, 0.0001),
            _atom("u3", 0.0002, 0.0002),
            _atom("u4", 30.0, 30.0),
        ]
        picker = FurthestSeedPicker()
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        assert picker.pick({0, 1, 2, 3}, matrix) == 3

    def test_tie_break_by_index(self) -> None:
        # 全部同距離 → index 昇順で 0
        atoms = [
            _atom("u1", 0.0, 0.0),
            _atom("u2", 0.0, 0.0),
            _atom("u3", 0.0, 0.0),
        ]
        picker = FurthestSeedPicker()
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        assert picker.pick({0, 1, 2}, matrix) == 0
