from __future__ import annotations

from matching.domain.model.atom import Atom
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.infrastructure.grouping._pairwise_distance_matrix import PairwiseDistanceMatrix
from matching.infrastructure.policy.haversine_distance_policy import HaversineDistancePolicy


def _atom(uid: str, lat: float, lng: float) -> Atom:
    user = User(user_id=UserId(uid), location=Location(latitude=lat, longitude=lng))
    return Atom.from_single(user)


class TestPairwiseDistanceMatrix:
    def test_diagonal_is_zero_and_symmetric(self) -> None:
        atoms = [
            _atom("u1", 35.0, 139.0),
            _atom("u2", 35.5, 139.5),
            _atom("u3", 36.0, 140.0),
        ]
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        assert len(matrix) == 3
        for i in range(3):
            assert matrix.distance(i, i) == 0.0
            for j in range(3):
                assert matrix.distance(i, j) == matrix.distance(j, i)

    def test_min_distance_to_set_excludes_self(self) -> None:
        atoms = [
            _atom("u1", 35.0, 139.0),
            _atom("u2", 35.0, 139.0),
            _atom("u3", 50.0, 50.0),
        ]
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        assert matrix.min_distance_to_set(0, [0, 1, 2]) == 0.0  # u1 - u2 same point

    def test_min_distance_to_set_returns_inf_when_empty(self) -> None:
        atoms = [_atom("u1", 35.0, 139.0)]
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        assert matrix.min_distance_to_set(0, [0]) == float("inf")

    def test_max_distance_to_set_excludes_self(self) -> None:
        atoms = [
            _atom("u1", 35.0, 139.0),
            _atom("u2", 35.5, 139.0),
            _atom("u3", 50.0, 50.0),
        ]
        matrix = PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())
        # u1 -> {u2, u3} の max は u3
        assert matrix.max_distance_to_set(0, [0, 1, 2]) == matrix.distance(0, 2)
