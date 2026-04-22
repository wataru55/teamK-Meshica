import pytest

from matching.domain.model.ids import DepartmentId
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
