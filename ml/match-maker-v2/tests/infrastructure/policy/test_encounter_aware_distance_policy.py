from __future__ import annotations

from collections.abc import Mapping
from datetime import UTC
from datetime import datetime
from datetime import timedelta

import pytest

from matching.domain.model.atom import Atom
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.infrastructure.policy.encounter_aware_distance_policy import EncounterAwareDistancePolicy
from matching.infrastructure.policy.exponential_decay_encounter_policy import ExponentialDecayEncounterPolicy
from matching.infrastructure.policy.haversine_distance_policy import HaversineDistancePolicy

_AS_OF = datetime(2026, 4, 29, 12, 0, 0, tzinfo=UTC)


def _user(uid: str, lat: float, lng: float, encounters: dict[str, list[datetime]] | None = None) -> User:
    encounters_with: dict[UserId, tuple[datetime, ...]] = {}
    if encounters:
        encounters_with = {UserId(peer): tuple(ts) for peer, ts in encounters.items()}
    return User(
        user_id=UserId(uid),
        location=Location(latitude=lat, longitude=lng),
        encounters_with=encounters_with,
    )


def _atom_single(user: User) -> Atom:
    return Atom.from_single(user)


def _atom_buddy(u1: User, u2: User) -> Atom:
    buddy = Buddy(buddy_id=BuddyId("b"), user_ids=(u1.user_id, u2.user_id))
    return Atom.from_buddy(buddy, {u1.user_id: u1, u2.user_id: u2})


def _build_policy(
    users: Mapping[UserId, User],
    alpha: float,
) -> EncounterAwareDistancePolicy:
    return EncounterAwareDistancePolicy(
        base=HaversineDistancePolicy(),
        encounter_policy=ExponentialDecayEncounterPolicy(),
        alpha=alpha,
        users=users,
        as_of=_AS_OF,
    )


class TestEncounterAwareDistancePolicy:
    def test_alpha_zero_returns_base_distance(self) -> None:
        ua = _user("a", 35.6580, 139.6989)
        ub = _user("b", 35.6800, 139.7400)
        policy = _build_policy({ua.user_id: ua, ub.user_id: ub}, alpha=0.0)
        base = HaversineDistancePolicy().distance_meters(_atom_single(ua), _atom_single(ub))
        assert policy.distance_meters(_atom_single(ua), _atom_single(ub)) == base

    def test_no_encounters_returns_base_distance(self) -> None:
        ua = _user("a", 35.6580, 139.6989)
        ub = _user("b", 35.6800, 139.7400)
        policy = _build_policy({ua.user_id: ua, ub.user_id: ub}, alpha=3.0)
        base = HaversineDistancePolicy().distance_meters(_atom_single(ua), _atom_single(ub))
        assert policy.distance_meters(_atom_single(ua), _atom_single(ub)) == base

    def test_recent_single_encounter_multiplies_distance_by_one_plus_alpha(self) -> None:
        # 今日の同席 1 回 → encounter_decay = 1.0 → eff = base × (1 + α)
        # 同位置 (距離 0) だと乗算されても 0 のままなので、わずかにずらして検証する
        ua = _user("a", 35.6580, 139.6989, encounters={"b": [_AS_OF]})
        ub = _user("b", 35.6580, 139.7000, encounters={"a": [_AS_OF]})
        users: Mapping[UserId, User] = {ua.user_id: ua, ub.user_id: ub}
        policy = _build_policy(users, alpha=3.0)
        base = HaversineDistancePolicy().distance_meters(_atom_single(ua), _atom_single(ub))
        eff = policy.distance_meters(_atom_single(ua), _atom_single(ub))
        assert eff == pytest.approx(base * (1.0 + 3.0 * 1.0), rel=1e-6)

    def test_old_encounter_window_exceeded_is_ignored(self) -> None:
        old = _AS_OF - timedelta(days=400)
        ua = _user("a", 35.6580, 139.6989, encounters={"b": [old]})
        ub = _user("b", 35.6800, 139.7400, encounters={"a": [old]})
        policy = _build_policy({ua.user_id: ua, ub.user_id: ub}, alpha=3.0)
        base = HaversineDistancePolicy().distance_meters(_atom_single(ua), _atom_single(ub))
        assert policy.distance_meters(_atom_single(ua), _atom_single(ub)) == base

    def test_buddy_atom_uses_average_pair_weight(self) -> None:
        # buddy (a, b) vs single c. encounters: a-c 1 回, b-c 0 回 → average = 0.5
        ua = _user("a", 35.6580, 139.6989, encounters={"c": [_AS_OF]})
        ub = _user("b", 35.6580, 139.6989)
        uc = _user("c", 35.6580, 139.7000, encounters={"a": [_AS_OF]})
        users: Mapping[UserId, User] = {
            ua.user_id: ua,
            ub.user_id: ub,
            uc.user_id: uc,
        }
        policy = _build_policy(users, alpha=3.0)
        atom_buddy = _atom_buddy(ua, ub)
        atom_single = _atom_single(uc)
        base = HaversineDistancePolicy().distance_meters(atom_buddy, atom_single)
        eff = policy.distance_meters(atom_buddy, atom_single)
        assert eff == pytest.approx(base * (1.0 + 3.0 * 0.5), rel=1e-6)

    def test_negative_alpha_raises(self) -> None:
        ua = _user("a", 35.6580, 139.6989)
        with pytest.raises(ValueError, match="alpha"):
            EncounterAwareDistancePolicy(
                base=HaversineDistancePolicy(),
                encounter_policy=ExponentialDecayEncounterPolicy(),
                alpha=-0.1,
                users={ua.user_id: ua},
                as_of=_AS_OF,
            )
