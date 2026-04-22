import random
from datetime import UTC
from datetime import datetime

from hypothesis import given
from hypothesis import settings
from hypothesis import strategies as st

from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.scoring_policy import DEFAULT_SCORING_POLICY
from matching.domain.service.compatibility_scoring import CompatibilityScoringService
from matching.infrastructure.greedy_grouping_algorithm import GreedyGroupingAlgorithm

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


def _make_algorithm(seed: int) -> GreedyGroupingAlgorithm:
    compatibility = CompatibilityScoringService(DEFAULT_SCORING_POLICY)
    return GreedyGroupingAlgorithm(
        compatibility=compatibility,
        rng_factory=lambda: random.Random(seed),
    )


_DEPT_CHOICES = ("d-A", "d-B", "d-C", "d-D")
_TAG_POOL = tuple(f"t-{i}" for i in range(6))


@st.composite
def _candidates_strategy(draw: st.DrawFn) -> dict[UserId, MatchCandidate]:
    pool_size = draw(st.integers(min_value=0, max_value=24))
    tag_subset = st.sets(st.sampled_from(_TAG_POOL), max_size=3)
    result: dict[UserId, MatchCandidate] = {}
    for i in range(pool_size):
        uid = UserId(f"u{i:02d}")
        dept = draw(st.sampled_from(_DEPT_CHOICES))
        topic_tags = draw(tag_subset)
        profile_tags = draw(tag_subset)
        result[uid] = MatchCandidate(
            user_id=uid,
            leaf_department_id=DepartmentId(dept),
            daily_topic_tag_ids=frozenset(TagId(t) for t in topic_tags),
            profile_topic_tag_ids=frozenset(TagId(t) for t in profile_tags),
        )
    return result


@given(candidates=_candidates_strategy(), seed=st.integers(min_value=0, max_value=10_000))
@settings(max_examples=40, deadline=None)
def test_partition_is_complete_and_disjoint(
    candidates: dict[UserId, MatchCandidate],
    seed: int,
) -> None:
    algo = _make_algorithm(seed)
    parties, unmatched = algo.group(candidates, _AS_OF)
    assigned = [u for p in parties for u in p]
    # disjoint
    assert len(set(assigned)) == len(assigned)
    assert set(assigned).isdisjoint(set(unmatched))
    # complete
    assert set(assigned) | set(unmatched) == set(candidates.keys())


@given(candidates=_candidates_strategy(), seed=st.integers(min_value=0, max_value=10_000))
@settings(max_examples=40, deadline=None)
def test_party_sizes_are_within_bounds(
    candidates: dict[UserId, MatchCandidate],
    seed: int,
) -> None:
    algo = _make_algorithm(seed)
    parties, _ = algo.group(candidates, _AS_OF)
    for p in parties:
        assert MIN_SIZE <= len(p) <= MAX_SIZE


@given(candidates=_candidates_strategy(), seed=st.integers(min_value=0, max_value=10_000))
@settings(max_examples=40, deadline=None)
def test_seed_determinism(
    candidates: dict[UserId, MatchCandidate],
    seed: int,
) -> None:
    r1 = _make_algorithm(seed).group(candidates, _AS_OF)
    r2 = _make_algorithm(seed).group(candidates, _AS_OF)
    assert r1 == r2


@given(candidates=_candidates_strategy(), seed=st.integers(min_value=0, max_value=10_000))
@settings(max_examples=40, deadline=None)
def test_unmatched_is_small_when_eligible(
    candidates: dict[UserId, MatchCandidate],
    seed: int,
) -> None:
    algo = _make_algorithm(seed)
    parties, unmatched = algo.group(candidates, _AS_OF)
    if len(candidates) < MIN_SIZE:
        # pool が 3 人未満なら全員 unmatched
        assert parties == []
        assert len(unmatched) == len(candidates)
    else:
        # eligible が >= 3 なら unmatched は 0〜2 人のみ（余り）
        assert len(unmatched) < MIN_SIZE
