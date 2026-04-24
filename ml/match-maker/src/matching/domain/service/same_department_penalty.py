from matching.domain.model.ids import DepartmentId


def same_department_penalty(
    a: DepartmentId | None,
    b: DepartmentId | None,
) -> float:
    if a is None or b is None:
        return 0.0
    return 1.0 if a == b else 0.0
