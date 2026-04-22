import pytest

from matching.domain.model.ids import TagId
from matching.domain.service.tag_affinity import tag_affinity


def _tags(*xs: str) -> frozenset[TagId]:
    return frozenset(TagId(x) for x in xs)


def test_both_empty_returns_empty_score() -> None:
    assert tag_affinity(_tags(), _tags(), empty_score=0.0) == 0.0


def test_both_empty_respects_custom_empty_score() -> None:
    assert tag_affinity(_tags(), _tags(), empty_score=0.5) == 0.5


def test_one_side_empty_returns_zero() -> None:
    assert tag_affinity(_tags("t1"), _tags(), empty_score=0.0) == 0.0


def test_full_overlap_returns_one() -> None:
    assert tag_affinity(_tags("t1", "t2"), _tags("t1", "t2"), empty_score=0.0) == 1.0


def test_partial_overlap_returns_jaccard() -> None:
    assert tag_affinity(_tags("t1", "t2"), _tags("t2", "t3"), empty_score=0.0) == pytest.approx(1 / 3)


def test_no_overlap_returns_zero() -> None:
    assert tag_affinity(_tags("t1"), _tags("t2"), empty_score=0.0) == 0.0


def test_symmetric() -> None:
    a = _tags("t1", "t2")
    b = _tags("t2", "t3")
    assert tag_affinity(a, b, empty_score=0.0) == tag_affinity(b, a, empty_score=0.0)


def test_empty_score_only_applies_when_both_empty() -> None:
    # どちらか一方でも tag があれば empty_score は使わず通常計算する
    assert tag_affinity(_tags("t1"), _tags(), empty_score=0.7) == 0.0
