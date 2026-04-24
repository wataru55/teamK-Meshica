from matching.domain.model.ids import DepartmentId
from matching.domain.service.same_department_penalty import same_department_penalty


def test_same_department_returns_one() -> None:
    d = DepartmentId("d-1")
    assert same_department_penalty(d, d) == 1.0


def test_different_department_returns_zero() -> None:
    a = DepartmentId("d-1")
    b = DepartmentId("d-2")
    assert same_department_penalty(a, b) == 0.0


def test_one_none_returns_zero() -> None:
    d = DepartmentId("d-1")
    assert same_department_penalty(None, d) == 0.0
    assert same_department_penalty(d, None) == 0.0


def test_both_none_returns_zero() -> None:
    assert same_department_penalty(None, None) == 0.0
