from __future__ import annotations

from collections.abc import Mapping
from datetime import UTC
from datetime import datetime

import pytest

from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.domain.service.distance_policy import DistancePolicy
from matching.infrastructure.policy.haversine_distance_policy import HaversineDistancePolicy

TOKYO_CENTER = Location(latitude=35.6588, longitude=139.7003)
OSAKA_CENTER = Location(latitude=34.6964, longitude=135.4945)


def haversine_factory(_users: Mapping[UserId, User], _as_of: datetime) -> DistancePolicy:
    """state を持たない `HaversineDistancePolicy` を `DistancePolicyFactory` 形に揃える test 用 helper。"""
    return HaversineDistancePolicy()


@pytest.fixture
def as_of() -> datetime:
    return datetime(2026, 4, 28, 12, 0, tzinfo=UTC)


def make_user(
    user_id_value: str,
    *,
    latitude: float | None = None,
    longitude: float | None = None,
) -> User:
    location = (
        Location(latitude=latitude, longitude=longitude) if latitude is not None and longitude is not None else None
    )
    return User(user_id=UserId(user_id_value), location=location)


def make_tokyo_user(user_id_value: str, *, offset_lat: float = 0.0, offset_lng: float = 0.0) -> User:
    """東京中心の座標から微妙にずらした user を作る。距離チェック用。"""
    return make_user(
        user_id_value,
        latitude=TOKYO_CENTER.latitude + offset_lat,
        longitude=TOKYO_CENTER.longitude + offset_lng,
    )


def make_osaka_user(user_id_value: str, *, offset_lat: float = 0.0, offset_lng: float = 0.0) -> User:
    return make_user(
        user_id_value,
        latitude=OSAKA_CENTER.latitude + offset_lat,
        longitude=OSAKA_CENTER.longitude + offset_lng,
    )
