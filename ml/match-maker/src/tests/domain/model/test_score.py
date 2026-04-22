import pytest

from matching.domain.model.score import Score


@pytest.mark.parametrize("value", [0.0, 0.5, 1.0])
def test_valid_range(value: float) -> None:
    score = Score(value)
    assert score.value == value


@pytest.mark.parametrize("value", [-0.01, 1.01, -1.0, 2.0])
def test_out_of_range_raises(value: float) -> None:
    with pytest.raises(ValueError, match=r"Score must be in \[0\.0, 1\.0\]"):
        Score(value)


def test_equality_and_hash() -> None:
    assert Score(0.5) == Score(0.5)
    assert hash(Score(0.5)) == hash(Score(0.5))
    assert Score(0.5) != Score(0.6)
