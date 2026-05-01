from __future__ import annotations

from collections.abc import Mapping
from collections.abc import Sequence
from datetime import UTC
from datetime import datetime

import pytest

from matching.application.run_matchmaking_use_case import RunMatchmakingUseCase
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.calc_distance import CalcDistance
from matching.domain.model.location import Location
from matching.domain.model.region import Region
from matching.domain.model.region import RegionId
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.domain.repository.user_repository import UserRepository
from matching.infrastructure.grouping.proximity_greedy_algorithm import ProximityGreedyAlgorithm
from matching.infrastructure.region.default_regions import build_default_regions
from tests.conftest import haversine_factory


class _FakeUserRepository(UserRepository):
    """テスト用 fake. PostGIS の代わりに Python 側で同等の region 判定を行う。"""

    def __init__(self, users: Mapping[UserId, User]) -> None:
        self._users = dict(users)

    def find_in_regions(
        self,
        user_ids: Sequence[UserId],
        regions: Sequence[Region],
        as_of: datetime,  # noqa: ARG002
    ) -> Mapping[UserId, User]:
        result_users: dict[UserId, User] = {}
        best_by_user: dict[UserId, tuple[RegionId, float]] = {}
        for uid in user_ids:
            user = self._users.get(uid)
            if user is None or user.location is None:
                continue
            for region in regions:
                distance = CalcDistance.haversine_meters(region.center, user.location)
                if distance > region.radius_meters:
                    continue
                existing = best_by_user.get(uid)
                if existing is None or distance < existing[1]:
                    best_by_user[uid] = (region.region_id, distance)
        for uid, (region_id, _) in best_by_user.items():
            base = self._users[uid]
            result_users[uid] = User(
                user_id=base.user_id,
                location=base.location,
                region_id=region_id,
                encounters_with=base.encounters_with,
            )
        return result_users


@pytest.fixture
def as_of() -> datetime:
    return datetime(2026, 4, 28, 12, 0, tzinfo=UTC)


@pytest.fixture
def regions() -> list[Region]:
    return build_default_regions(radius_meters=15_000.0)


def _tokyo_user(uid: str, *, offset_lat: float = 0.0, offset_lng: float = 0.0) -> User:
    return User(
        user_id=UserId(uid),
        location=Location(latitude=35.6588 + offset_lat, longitude=139.7003 + offset_lng),
    )


def _osaka_user(uid: str, *, offset_lat: float = 0.0, offset_lng: float = 0.0) -> User:
    return User(
        user_id=UserId(uid),
        location=Location(latitude=34.6964 + offset_lat, longitude=135.4945 + offset_lng),
    )


def _make_repo(users: dict[UserId, User]) -> _FakeUserRepository:
    return _FakeUserRepository(users=users)


def _build_use_case(
    repo: _FakeUserRepository,
    regions: Sequence[Region],
) -> RunMatchmakingUseCase:
    return RunMatchmakingUseCase(
        repository=repo,
        grouping=ProximityGreedyAlgorithm(distance_policy_factory=haversine_factory),
        regions=regions,
    )


class TestRunMatchmakingUseCaseBasic:
    def test_returns_one_party_for_four_users(
        self,
        as_of: datetime,
        regions: list[Region],
    ) -> None:
        users = {UserId(f"u{i}"): _tokyo_user(f"u{i}", offset_lat=0.0001 * i) for i in range(4)}
        use_case = _build_use_case(_make_repo(users), regions)
        result = use_case.execute([UserId(f"u{i}") for i in range(4)], as_of)
        assert len(result.parties) == 1
        assert len(result.parties[0]) == 4
        assert result.unmatched_user_ids == []

    def test_invalid_users_propagate_to_unmatched(
        self,
        as_of: datetime,
        regions: list[Region],
    ) -> None:
        users = {UserId("u1"): User(user_id=UserId("u1"), location=None)}
        use_case = _build_use_case(_make_repo(users), regions)
        result = use_case.execute([UserId("u1")], as_of)
        assert result.parties == []
        assert result.unmatched_user_ids == [UserId("u1")]


class TestRunMatchmakingUseCaseRegion:
    def test_users_split_by_region(
        self,
        as_of: datetime,
        regions: list[Region],
    ) -> None:
        # 東京 4 + 大阪 4 → 2 party (region 別)
        users: dict[UserId, User] = {}
        for i in range(4):
            users[UserId(f"t{i}")] = _tokyo_user(f"t{i}", offset_lat=0.0001 * i)
        for i in range(4):
            users[UserId(f"o{i}")] = _osaka_user(f"o{i}", offset_lat=0.0001 * i)
        use_case = _build_use_case(_make_repo(users), regions)
        result = use_case.execute(list(users.keys()), as_of)
        assert len(result.parties) == 2
        assert result.unmatched_user_ids == []
        for party in result.parties:
            prefixes = {uid.value[0] for uid in party.members}
            assert len(prefixes) == 1  # 東京 / 大阪が混ざらない

    def test_buddy_in_different_regions_is_unmatched(
        self,
        as_of: datetime,
        regions: list[Region],
    ) -> None:
        users = {UserId("t1"): _tokyo_user("t1"), UserId("o1"): _osaka_user("o1")}
        buddies = [Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("t1"), UserId("o1")))]
        use_case = _build_use_case(_make_repo(users), regions)
        result = use_case.execute([], as_of, buddies)
        assert result.parties == []
        assert result.unmatched_buddy_ids == [BuddyId("b1")]

    def test_user_outside_regions_is_unmatched(
        self,
        as_of: datetime,
        regions: list[Region],
    ) -> None:
        # 札幌 (どの region の半径にも含まれない) のユーザーは unmatched
        users = {
            UserId("s1"): User(
                user_id=UserId("s1"),
                location=Location(latitude=43.0618, longitude=141.3545),
            )
        }
        use_case = _build_use_case(_make_repo(users), regions)
        result = use_case.execute([UserId("s1")], as_of)
        assert result.parties == []
        assert result.unmatched_user_ids == [UserId("s1")]
