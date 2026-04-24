import pytest

from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import Party
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId


@pytest.mark.parametrize("cls", [UserId, DepartmentId, TagId])
def test_non_empty_required(cls: type) -> None:
    with pytest.raises(ValueError, match="non-empty"):
        cls("")


def test_user_id_equality_and_hash() -> None:
    a = UserId("u-1")
    b = UserId("u-1")
    c = UserId("u-2")
    assert a == b
    assert a != c
    assert hash(a) == hash(b)
    assert {a, b, c} == {a, c}


def test_ids_are_distinct_types() -> None:
    assert UserId("x") != DepartmentId("x")
    assert DepartmentId("x") != TagId("x")


def test_party_rejects_empty_and_unsorted() -> None:
    u1, u2 = UserId("a"), UserId("b")
    no_members: tuple[UserId, ...] = tuple()
    with pytest.raises(ValueError, match="at least one member"):
        Party(members=no_members)
    with pytest.raises(ValueError, match="ascending order"):
        Party(members=(u2, u1))


def test_party_from_user_ids_sorts() -> None:
    u1, u2, u3 = UserId("u1"), UserId("u2"), UserId("u3")
    p = Party.from_user_ids([u3, u1, u2])
    assert list(p) == [u1, u2, u3]
    assert p == Party(members=(u1, u2, u3))
