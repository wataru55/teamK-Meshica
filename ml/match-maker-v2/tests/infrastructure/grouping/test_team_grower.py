from __future__ import annotations

import pytest

from matching.domain.model.atom import Atom
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.infrastructure.grouping._pairwise_distance_matrix import PairwiseDistanceMatrix
from matching.infrastructure.grouping._team_grower import TeamGrower
from matching.infrastructure.policy.haversine_distance_policy import HaversineDistancePolicy


def _single(uid: str, lat: float, lng: float) -> Atom:
    return Atom.from_single(User(user_id=UserId(uid), location=Location(latitude=lat, longitude=lng)))


def _buddy(buddy_id: str, u1: str, u2: str, lat: float, lng: float) -> Atom:
    users = {
        UserId(u1): User(user_id=UserId(u1), location=Location(latitude=lat, longitude=lng)),
        UserId(u2): User(user_id=UserId(u2), location=Location(latitude=lat, longitude=lng)),
    }
    return Atom.from_buddy(
        Buddy(buddy_id=BuddyId(buddy_id), user_ids=(UserId(u1), UserId(u2))),
        users,
    )


class TestTeamGrowerConstructor:
    def test_invalid_constraints_raise(self) -> None:
        with pytest.raises(ValueError):
            TeamGrower(min_size=4, max_size=3)
        with pytest.raises(ValueError):
            TeamGrower(min_size=0, max_size=6)


class TestTeamGrowerGrow:
    def _matrix(self, atoms: list[Atom]) -> PairwiseDistanceMatrix:
        return PairwiseDistanceMatrix.compute(atoms, HaversineDistancePolicy())

    def test_target_4_with_singles(self) -> None:
        atoms = [_single(f"u{i}", float(i) * 0.001, 0.0) for i in range(5)]
        grower = TeamGrower(min_size=4, max_size=6)
        team = grower.grow(
            seed_idx=0,
            target_people=4,
            atoms=atoms,
            matrix=self._matrix(atoms),
            available={0, 1, 2, 3, 4},
        )
        assert team is not None
        assert sum(atoms[i].people_count for i in team) == 4

    def test_target_5_with_singles(self) -> None:
        atoms = [_single(f"u{i}", float(i) * 0.001, 0.0) for i in range(6)]
        grower = TeamGrower(min_size=4, max_size=6)
        team = grower.grow(
            seed_idx=0,
            target_people=5,
            atoms=atoms,
            matrix=self._matrix(atoms),
            available={0, 1, 2, 3, 4, 5},
        )
        assert team is not None
        assert sum(atoms[i].people_count for i in team) == 5

    def test_below_min_returns_none(self) -> None:
        atoms = [_single(f"u{i}", float(i) * 0.001, 0.0) for i in range(3)]
        grower = TeamGrower(min_size=4, max_size=6)
        team = grower.grow(
            seed_idx=0,
            target_people=4,
            atoms=atoms,
            matrix=self._matrix(atoms),
            available={0, 1, 2},
        )
        assert team is None

    def test_buddy_with_singles_target_4(self) -> None:
        # buddy(2) + single + single = 4 ぴったり
        atoms = [
            _buddy("b1", "u1", "u2", 0.0, 0.0),
            _single("u3", 0.0001, 0.0),
            _single("u4", 0.0002, 0.0),
            _single("u5", 0.0003, 0.0),
        ]
        grower = TeamGrower(min_size=4, max_size=6)
        team = grower.grow(
            seed_idx=0,
            target_people=4,
            atoms=atoms,
            matrix=self._matrix(atoms),
            available={0, 1, 2, 3},
        )
        assert team is not None
        assert sum(atoms[i].people_count for i in team) == 4

    def test_buddy_overshoots_target_but_within_max(self) -> None:
        # target=5 but only buddy(2) avail after seed -> 1 + 2 + 2 = 5 ぴったり可能
        atoms = [
            _single("u_seed", 0.0, 0.0),
            _buddy("b1", "u1", "u2", 0.0001, 0.0),
            _buddy("b2", "u3", "u4", 0.0002, 0.0),
        ]
        grower = TeamGrower(min_size=4, max_size=6)
        team = grower.grow(
            seed_idx=0,
            target_people=5,
            atoms=atoms,
            matrix=self._matrix(atoms),
            available={0, 1, 2},
        )
        assert team is not None
        assert sum(atoms[i].people_count for i in team) == 5

    def test_buddy_only_target_unreachable_falls_back_to_max(self) -> None:
        # target=5, available = 3 buddies. ぴったり 5 不可能だが 6 (= MAX) で吸収許容
        atoms = [
            _buddy("b1", "u1", "u2", 0.0, 0.0),
            _buddy("b2", "u3", "u4", 0.0001, 0.0),
            _buddy("b3", "u5", "u6", 0.0002, 0.0),
        ]
        grower = TeamGrower(min_size=4, max_size=6)
        team = grower.grow(
            seed_idx=0,
            target_people=5,
            atoms=atoms,
            matrix=self._matrix(atoms),
            available={0, 1, 2},
        )
        assert team is not None
        people = sum(atoms[i].people_count for i in team)
        assert 4 <= people <= 6
