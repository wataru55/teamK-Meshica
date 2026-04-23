import random
from collections.abc import Mapping
from collections.abc import Sequence
from dataclasses import dataclass
from datetime import datetime
from math import ceil

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate


@dataclass(frozen=True, slots=True)
class _SingleAtom:
    user_id: UserId


@dataclass(frozen=True, slots=True)
class _BuddyAtom:
    buddy_id: BuddyId
    user_ids: tuple[UserId, UserId]


class RandomGroupingAlgorithm:
    def __init__(self, rng: random.Random | None = None) -> None:
        self._rng = rng if rng is not None else random.Random()

    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,  # noqa: ARG002
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> GroupingResult:
        return _shuffle_then_pack(list(candidates.keys()), buddy_groups, self._rng)


def _shuffle_then_pack(
    single_user_ids: list[UserId],
    buddy_groups: Sequence[BuddyGroup],
    rng: random.Random,
) -> GroupingResult:
    shuffled_singles, shuffled_buddies = _build_shuffled_atoms(
        single_user_ids, buddy_groups, rng
    )
    available_singles = len(shuffled_singles)
    available_buddies = len(shuffled_buddies)
    total_people = available_singles + 2 * available_buddies

    if total_people < MIN_SIZE:
        return _assemble_result([], [], shuffled_singles, shuffled_buddies)

    for size_plan in _build_candidate_party_size_plans(total_people):
        b_per_party = _solve_buddy_allocation(
            size_plan, available_singles, available_buddies
        )
        if b_per_party is None:
            continue
        return _assemble_result(
            size_plan, b_per_party, shuffled_singles, shuffled_buddies
        )

    return _assemble_result([], [], shuffled_singles, shuffled_buddies)


def _build_shuffled_atoms(
    single_user_ids: list[UserId],
    buddy_groups: Sequence[BuddyGroup],
    rng: random.Random,
) -> tuple[list[_SingleAtom], list[_BuddyAtom]]:
    """single / buddy を atom 化し、type ごとに独立 shuffle する。"""
    shuffled_singles = [_SingleAtom(uid) for uid in single_user_ids]
    shuffled_buddies = [_BuddyAtom(g.buddy_id, g.user_ids) for g in buddy_groups]
    rng.shuffle(shuffled_singles)
    rng.shuffle(shuffled_buddies)
    return shuffled_singles, shuffled_buddies


def _solve_buddy_allocation(
    size_plan: list[int],
    available_singles: int,
    available_buddies: int,
) -> list[int] | None:
    matched_people = sum(size_plan)
    per_party_max = [s // 2 for s in size_plan]

    b_min = max(0, ceil((matched_people - available_singles) / 2))
    b_max = min(available_buddies, sum(per_party_max))
    if b_min > b_max:
        return None

    b_total = b_max

    b_per_party = [0] * len(size_plan)
    order = sorted(range(len(size_plan)), key=lambda i: -per_party_max[i])
    remaining = b_total
    for i in order:
        take = min(per_party_max[i], remaining)
        b_per_party[i] = take
        remaining -= take
    assert remaining == 0
    return b_per_party


def _assemble_result(
    size_plan: list[int],
    b_per_party: list[int],
    shuffled_singles: list[_SingleAtom],
    shuffled_buddies: list[_BuddyAtom],
) -> GroupingResult:
    """決定した b_per_party に従って、shuffle 順を保ったまま atom を流し込む。"""
    parties: list[list[UserId]] = []
    s_cursor = 0
    b_cursor = 0
    for s_i, b_i in zip(size_plan, b_per_party, strict=True):
        party_user_ids: list[UserId] = []
        for buddy in shuffled_buddies[b_cursor : b_cursor + b_i]:
            party_user_ids.extend(buddy.user_ids)
        single_count = s_i - 2 * b_i
        for single in shuffled_singles[s_cursor : s_cursor + single_count]:
            party_user_ids.append(single.user_id)
        parties.append(party_user_ids)
        b_cursor += b_i
        s_cursor += single_count

    return GroupingResult(
        parties=parties,
        unmatched_user_ids=[a.user_id for a in shuffled_singles[s_cursor:]],
        unmatched_buddy_ids=[a.buddy_id for a in shuffled_buddies[b_cursor:]],
    )


def _build_candidate_party_size_plans(total_people: int) -> list[list[int]]:
    """matched_people を total_people から MIN_SIZE まで降順に走査し、

    4/5/6 の和で表せる構成を優先順位付きで列挙する。
    優先順位:
      1. matched_people が大きい (= unmatched が少ない)
      2. size 4 party の数が多い
      3. size 5 party の数が多い
      4. size 6 party の数が少ない
    """
    candidates: list[list[int]] = []
    for matched_people in range(total_people, MIN_SIZE - 1, -1):
        plans = _enumerate_size_plans(matched_people)
        plans.sort(
            key=lambda plan: (
                -_count_size(plan, 4),
                -_count_size(plan, 5),
                _count_size(plan, 6),
            )
        )
        candidates.extend(plans)
    return candidates


def _enumerate_size_plans(matched_people: int) -> list[list[int]]:
    """4/5/6 の和で matched_people を作る (順序を区別しない) 全パターンを返す。"""
    plans: list[list[int]] = []

    def dfs(remaining: int, current: list[int], min_size: int) -> None:
        if remaining == 0:
            plans.append(list(current))
            return
        for size in (4, 5, 6):
            if size < min_size or remaining < size:
                continue
            current.append(size)
            dfs(remaining - size, current, size)
            current.pop()

    dfs(matched_people, [], MIN_SIZE)
    return plans


def _count_size(plan: list[int], size: int) -> int:
    return sum(1 for s in plan if s == size)
