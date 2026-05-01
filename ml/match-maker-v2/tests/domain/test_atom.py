from __future__ import annotations

import pytest

from matching.domain.model.atom import Atom
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


class TestAtomFromSingle:
    def test_constructs_single_atom(self) -> None:
        user = User(
            user_id=UserId("u1"),
            location=Location(latitude=35.0, longitude=139.0),
        )
        atom = Atom.from_single(user)
        assert atom.user_ids == (UserId("u1"),)
        assert atom.representative_location.latitude == 35.0
        assert atom.is_buddy is False
        assert atom.people_count == 1

    def test_null_location_raises(self) -> None:
        user = User(user_id=UserId("u1"), location=None)
        with pytest.raises(ValueError):
            Atom.from_single(user)


class TestAtomFromBuddy:
    def test_uses_average_location(self) -> None:
        u1 = User(user_id=UserId("u1"), location=Location(latitude=10.0, longitude=20.0))
        u2 = User(user_id=UserId("u2"), location=Location(latitude=30.0, longitude=40.0))
        b = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        atom = Atom.from_buddy(b, {UserId("u1"): u1, UserId("u2"): u2})
        assert atom.user_ids == (UserId("u1"), UserId("u2"))
        assert atom.representative_location.latitude == 20.0
        assert atom.representative_location.longitude == 30.0
        assert atom.is_buddy is True
        assert atom.buddy_id == BuddyId("b1")
        assert atom.people_count == 2

    def test_null_location_raises(self) -> None:
        u1 = User(user_id=UserId("u1"), location=None)
        u2 = User(user_id=UserId("u2"), location=Location(latitude=0.0, longitude=0.0))
        b = Buddy(buddy_id=BuddyId("b1"), user_ids=(UserId("u1"), UserId("u2")))
        with pytest.raises(ValueError):
            Atom.from_buddy(b, {UserId("u1"): u1, UserId("u2"): u2})
