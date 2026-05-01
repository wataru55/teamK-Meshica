from __future__ import annotations

from datetime import UTC
from datetime import datetime

import pytest

from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.infrastructure.grouping.proximity_greedy_algorithm import ProximityGreedyAlgorithm
from tests.conftest import haversine_factory


def _user(uid: str, lat: float, lng: float) -> User:
    return User(user_id=UserId(uid), location=Location(latitude=lat, longitude=lng))


@pytest.fixture
def algorithm() -> ProximityGreedyAlgorithm:
    return ProximityGreedyAlgorithm(distance_policy_factory=haversine_factory)


@pytest.fixture
def as_of() -> datetime:
    return datetime(2026, 4, 28, 12, 0, tzinfo=UTC)


class TestEmptyAndSmallInput:
    def test_empty_returns_empty(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        result = algorithm.group({}, as_of, [])
        assert result.parties == []
        assert result.unmatched_user_ids == []
        assert result.unmatched_buddy_ids == []

    def test_below_min_returns_all_unmatched(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users = {UserId(f"u{i}"): _user(f"u{i}", 35.0, 139.0) for i in range(3)}
        result = algorithm.group(users, as_of, [])
        assert result.parties == []
        assert sorted(u.value for u in result.unmatched_user_ids) == ["u0", "u1", "u2"]


class TestBasicGrouping:
    def test_four_users_produce_one_party(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users = {UserId(f"u{i}"): _user(f"u{i}", 35.0 + 0.0001 * i, 139.0) for i in range(4)}
        result = algorithm.group(users, as_of, [])
        assert len(result.parties) == 1
        assert len(result.parties[0]) == 4
        assert result.unmatched_user_ids == []

    def test_eight_users_produce_two_parties(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users: dict[UserId, User] = {}
        # cluster A
        for i in range(4):
            users[UserId(f"a{i}")] = _user(f"a{i}", 35.0 + 0.0001 * i, 139.0)
        # cluster B (very far)
        for i in range(4):
            users[UserId(f"b{i}")] = _user(f"b{i}", 50.0 + 0.0001 * i, 100.0)
        result = algorithm.group(users, as_of, [])
        assert len(result.parties) == 2
        # 各 party は cluster 内で組まれていることを期待 (近接優先)
        for party in result.parties:
            prefixes = {uid.value[0] for uid in party.members}
            assert len(prefixes) == 1


class TestLeftoverAbsorption:
    """末尾吸収: N=9 -> (4, 5), N=10 -> (4, 6) など、leftover を最小化する。"""

    def test_n9_yields_4_and_5(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users = {UserId(f"u{i}"): _user(f"u{i}", 35.0 + 0.0001 * i, 139.0) for i in range(9)}
        result = algorithm.group(users, as_of, [])
        sizes = sorted(len(p) for p in result.parties)
        assert sizes == [4, 5]
        assert result.unmatched_user_ids == []

    def test_n10_yields_4_and_6(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users = {UserId(f"u{i}"): _user(f"u{i}", 35.0 + 0.0001 * i, 139.0) for i in range(10)}
        result = algorithm.group(users, as_of, [])
        sizes = sorted(len(p) for p in result.parties)
        assert sizes == [4, 6]
        assert result.unmatched_user_ids == []

    def test_n11_yields_5_and_6(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users = {UserId(f"u{i}"): _user(f"u{i}", 35.0 + 0.0001 * i, 139.0) for i in range(11)}
        result = algorithm.group(users, as_of, [])
        sizes = sorted(len(p) for p in result.parties)
        assert sizes == [5, 6]
        assert result.unmatched_user_ids == []

    def test_n13_yields_4_4_5(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users = {UserId(f"u{i}"): _user(f"u{i}", 35.0 + 0.0001 * i, 139.0) for i in range(13)}
        result = algorithm.group(users, as_of, [])
        sizes = sorted(len(p) for p in result.parties)
        assert sizes == [4, 4, 5]
        assert result.unmatched_user_ids == []

    def test_n7_yields_6_with_one_unmatched(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        # 7 = [6] + 1 unmatched (matched_people 最大優先)
        users = {UserId(f"u{i}"): _user(f"u{i}", 35.0 + 0.0001 * i, 139.0) for i in range(7)}
        result = algorithm.group(users, as_of, [])
        sizes = sorted(len(p) for p in result.parties)
        assert sizes == [6]
        assert len(result.unmatched_user_ids) == 1


class TestBuddyHandling:
    def test_buddy_kept_together(self, algorithm: ProximityGreedyAlgorithm, as_of: datetime) -> None:
        users = {
            UserId("b1u1"): _user("b1u1", 35.0, 139.0),
            UserId("b1u2"): _user("b1u2", 35.0, 139.0),
            UserId("u3"): _user("u3", 35.0001, 139.0),
            UserId("u4"): _user("u4", 35.0002, 139.0),
        }
        buddies = [Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("b1u1"), UserId("b1u2")))]
        result = algorithm.group(users, as_of, buddies)
        assert len(result.parties) == 1
        member_set = {u.value for u in result.parties[0].members}
        assert {"b1u1", "b1u2"}.issubset(member_set)
