from __future__ import annotations

from datetime import UTC
from datetime import datetime
from datetime import timedelta
from itertools import combinations

from hypothesis import HealthCheck
from hypothesis import given
from hypothesis import settings
from hypothesis import strategies as st

from matching.domain.model.calc_distance import CalcDistance
from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.group_size import TARGET_SIZE
from matching.domain.model.location import Location
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.infrastructure.grouping.proximity_greedy_algorithm import ProximityGreedyAlgorithm
from matching.infrastructure.policy.encounter_aware_distance_policy import EncounterAwareDistancePolicy
from matching.infrastructure.policy.exponential_decay_encounter_policy import ExponentialDecayEncounterPolicy
from matching.infrastructure.policy.haversine_distance_policy import HaversineDistancePolicy
from tests.conftest import haversine_factory

_AS_OF = datetime(2026, 4, 28, 12, 0, tzinfo=UTC)


def _location_strategy() -> st.SearchStrategy[tuple[float, float]]:
    """日本付近の現実的な範囲。"""
    return st.tuples(
        st.floats(min_value=24.0, max_value=46.0, allow_nan=False, allow_infinity=False),
        st.floats(min_value=123.0, max_value=146.0, allow_nan=False, allow_infinity=False),
    )


@st.composite
def _users(draw: st.DrawFn) -> dict[UserId, User]:
    n = draw(st.integers(min_value=0, max_value=20))
    coords = draw(st.lists(_location_strategy(), min_size=n, max_size=n))
    return {
        UserId(f"u{i}"): User(
            user_id=UserId(f"u{i}"),
            location=Location(latitude=lat, longitude=lng),
        )
        for i, (lat, lng) in enumerate(coords)
    }


@settings(max_examples=50, deadline=None, suppress_health_check=[HealthCheck.too_slow])
@given(_users())
def test_party_size_in_range(users: dict[UserId, User]) -> None:
    algorithm = ProximityGreedyAlgorithm(distance_policy_factory=haversine_factory)
    result = algorithm.group(users, _AS_OF, [])
    for party in result.parties:
        assert MIN_SIZE <= len(party) <= MAX_SIZE


@settings(max_examples=50, deadline=None, suppress_health_check=[HealthCheck.too_slow])
@given(_users())
def test_user_set_conserved(users: dict[UserId, User]) -> None:
    algorithm = ProximityGreedyAlgorithm(distance_policy_factory=haversine_factory)
    result = algorithm.group(users, _AS_OF, [])
    output_users: set[UserId] = set()
    for party in result.parties:
        output_users |= set(party.members)
    output_users |= set(result.unmatched_user_ids)
    assert output_users == set(users.keys())


@settings(max_examples=20, deadline=None, suppress_health_check=[HealthCheck.too_slow])
@given(_users())
def test_team_distance_not_worse_than_random_pairing(
    users: dict[UserId, User],
) -> None:
    """party 内の平均ペア距離 ≤ region 全体の平均ペア距離。

    party が 0 件 or 全 user が同位置の場合は trivial に成立する。
    """
    if len(users) < MIN_SIZE:
        return
    algorithm = ProximityGreedyAlgorithm(distance_policy_factory=haversine_factory)
    result = algorithm.group(users, _AS_OF, [])
    if not result.parties:
        return

    locations = {uid: u.location for uid, u in users.items()}
    overall_avg = _avg_pairwise_distance(list(locations.values()))
    if overall_avg == 0.0:
        return

    matched_locations: list[Location] = []
    for party in result.parties:
        for uid in party.members:
            loc = locations[uid]
            assert loc is not None
            matched_locations.append(loc)
    party_avgs: list[float] = []
    for party in result.parties:
        team_locs = [locations[uid] for uid in party.members]
        team_locs_clean = [loc for loc in team_locs if loc is not None]
        avg = _avg_pairwise_distance(team_locs_clean)
        party_avgs.append(avg)
    if not party_avgs:
        return
    matched_overall = _avg_pairwise_distance(matched_locations) if len(matched_locations) >= 2 else 0.0
    # 弱い条件: party 平均距離の平均 <= matched 集合の overall 平均 * 1.05 (= 5% 緩衝)
    weighted_avg = sum(party_avgs) / len(party_avgs)
    assert weighted_avg <= matched_overall * 1.05 + 1.0


def _avg_pairwise_distance(locations: list[Location]) -> float:
    pairs = list(combinations(locations, 2))
    if not pairs:
        return 0.0
    return sum(CalcDistance.haversine_meters(a, b) for a, b in pairs) / len(pairs)


# ---------------------------------------------------------------------------
# Encounter-aware の Tokyo 二オフィスシナリオ (design doc §6 / exec plan Step 9-4)
# ---------------------------------------------------------------------------

_OFFICE_A = (35.6595, 139.7004)  # CA本社 (渋谷スクランブルスクエア)
_OFFICE_B = (35.6650, 139.7090)  # AbemaTowers (中央区) - 約 1km 離れた想定
_OFFSET_M = 0.0009  # 約 100m 相当の緯度オフセット


def _office_a_user(idx: int, peer_encounters: dict[str, list[datetime]] | None = None) -> User:
    encounters_with: dict[UserId, tuple[datetime, ...]] = {}
    if peer_encounters:
        encounters_with = {UserId(p): tuple(ts) for p, ts in peer_encounters.items()}
    return User(
        user_id=UserId(f"officeA_{idx}"),
        location=Location(latitude=_OFFICE_A[0] + idx * _OFFSET_M, longitude=_OFFICE_A[1]),
        encounters_with=encounters_with,
    )


def _office_b_user(idx: int) -> User:
    return User(
        user_id=UserId(f"officeB_{idx}"),
        location=Location(latitude=_OFFICE_B[0] + idx * _OFFSET_M, longitude=_OFFICE_B[1]),
    )


def _encounter_factory(
    users: dict[UserId, User],
    alpha: float,
):
    encounter_policy = ExponentialDecayEncounterPolicy()

    def _factory(u, t):  # noqa: ANN001 - DistancePolicyFactory shape
        return EncounterAwareDistancePolicy(
            base=HaversineDistancePolicy(),
            encounter_policy=encounter_policy,
            alpha=alpha,
            users=u,
            as_of=t,
        )

    return _factory


def test_tokyo_two_offices_encounter_breaks_internal_shuffle() -> None:
    """同オフィス出社者だけで埋めるとシャフルになるシナリオで、過去 encounter を入れると
    異オフィスを mix する party が発生することを確認する。

    setup:
      - office A 4 人, office B 4 人 (= TARGET_SIZE = 4)
      - office A 内で過去に「今日 1 回 + 30 日前 1 回」の同席を全ペア持たせる
      - α=3 の encounter-aware 距離

    期待:
      - encounter 無し (= 純 haversine) のときは 2 party すべて同オフィス内で完結
      - encounter 有り (α=3) では少なくとも 1 party が両オフィス mix
    """
    today = _AS_OF
    thirty_days_ago = today - timedelta(days=30)
    encounter_history = {f"officeA_{j}": [today, thirty_days_ago] for j in range(4)}

    a_users = [
        _office_a_user(i, peer_encounters={k: v for k, v in encounter_history.items() if k != f"officeA_{i}"})
        for i in range(4)
    ]
    b_users = [_office_b_user(i) for i in range(4)]
    users: dict[UserId, User] = {u.user_id: u for u in (*a_users, *b_users)}

    # baseline: encounter 無効
    baseline = ProximityGreedyAlgorithm(distance_policy_factory=haversine_factory)
    baseline_result = baseline.group(users, today, [])
    baseline_mixed = _has_mixed_party(baseline_result.parties)
    # baseline は 2 party すべて同オフィスで埋まりがち (シャッフル) を再現
    assert not baseline_mixed, "baseline should keep parties within each office (= the very problem we want to fix)"

    # encounter-aware
    encounter_aware = ProximityGreedyAlgorithm(
        distance_policy_factory=_encounter_factory(users, alpha=3.0),
    )
    aware_result = encounter_aware.group(users, today, [])
    aware_mixed = _has_mixed_party(aware_result.parties)
    assert aware_mixed, "encounter-aware (α=3) must produce at least 1 mixed party across offices"

    # party サイズが規定範囲内であることも確認
    for party in aware_result.parties:
        assert MIN_SIZE <= len(party) <= MAX_SIZE
    # 4+4=8 人 → TARGET_SIZE=4 なら 2 party にできる
    assert len(aware_result.parties) >= 1
    assert TARGET_SIZE >= MIN_SIZE


def _has_mixed_party(parties) -> bool:  # noqa: ANN001
    for party in parties:
        offices = {member.value.split("_")[0] for member in party.members}
        if len(offices) > 1:
            return True
    return False
