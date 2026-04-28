import random
from collections.abc import Mapping
from collections.abc import Sequence
from dataclasses import dataclass
from datetime import datetime

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import Party
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.infrastructure._buddy_allocation import BuddyAllocator
from matching.infrastructure._party_size_planner import PartySizePlanner


@dataclass(frozen=True, slots=True)
class _SingleAtom:
    user_id: UserId


@dataclass(frozen=True, slots=True)
class _BuddyAtom:
    buddy_id: BuddyId
    user_ids: tuple[UserId, UserId]


class RandomGroupingAlgorithm:
    def __init__(
        self,
        rng: random.Random | None = None,
        planner: PartySizePlanner | None = None,
        allocator: BuddyAllocator | None = None,
    ) -> None:
        self._rng = rng if rng is not None else random.Random()
        self._planner = planner if planner is not None else PartySizePlanner()
        self._allocator = allocator if allocator is not None else BuddyAllocator()

    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,  # noqa: ARG002
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> GroupingResult:
        execution = _GroupingExecution(
            single_user_ids=list(candidates.keys()),
            buddy_groups=buddy_groups,
            rng=self._rng,
            planner=self._planner,
            allocator=self._allocator,
        )
        return execution.run()


class _GroupingExecution:
    """1 回の matching 実行を担う一過性のクラス。

    - shuffle 結果と探索結果を instance 状態として保持する
    - `run()` が外部 I/F (= GroupingResult を返す)
    - 各 phase は private method として責務を分離する
    """

    def __init__(
        self,
        single_user_ids: list[UserId],
        buddy_groups: Sequence[BuddyGroup],
        rng: random.Random,
        planner: PartySizePlanner,
        allocator: BuddyAllocator,
    ) -> None:
        self._rng = rng
        self._planner = planner
        self._allocator = allocator
        self._singles: list[_SingleAtom] = [_SingleAtom(uid) for uid in single_user_ids]
        self._buddies: list[_BuddyAtom] = [_BuddyAtom(g.buddy_id, g.user_ids) for g in buddy_groups]

    def run(self) -> GroupingResult:
        self._shuffle_atoms()
        plan = self._find_best_feasible_plan()
        if plan is None:
            return self._all_unmatched()
        size_plan, b_per_party = plan
        return self._assemble_result(size_plan, b_per_party)

    def _shuffle_atoms(self) -> None:
        """single / buddy を type ごとに独立 shuffle する。"""
        self._rng.shuffle(self._singles)
        self._rng.shuffle(self._buddies)

    def _find_best_feasible_plan(self) -> tuple[list[int], list[int]] | None:
        """優先度順の size_plan を走査し、最初に buddy 配分が成立した plan を採用する。"""
        available_singles = len(self._singles)
        available_buddies = len(self._buddies)
        total_people = available_singles + 2 * available_buddies
        for size_plan in self._planner.iter_plans(total_people):
            b_per_party = self._allocator.solve(size_plan, available_singles, available_buddies)
            if b_per_party is not None:
                return size_plan, b_per_party
        return None

    def _all_unmatched(self) -> GroupingResult:
        return GroupingResult(
            parties=[],
            unmatched_user_ids=[a.user_id for a in self._singles],
            unmatched_buddy_ids=[a.buddy_id for a in self._buddies],
        )

    def _assemble_result(self, size_plan: list[int], b_per_party: list[int]) -> GroupingResult:
        """決定した b_per_party に従って、shuffle 順を保ったまま atom を流し込む。"""
        parties: list[Party] = []
        s_cursor = 0
        b_cursor = 0
        for s_i, b_i in zip(size_plan, b_per_party, strict=True):
            party_user_ids: list[UserId] = []
            for buddy in self._buddies[b_cursor : b_cursor + b_i]:
                party_user_ids.extend(buddy.user_ids)
            single_count = s_i - 2 * b_i
            for single in self._singles[s_cursor : s_cursor + single_count]:
                party_user_ids.append(single.user_id)
            parties.append(Party.from_user_ids(party_user_ids))
            b_cursor += b_i
            s_cursor += single_count

        return GroupingResult(
            parties=parties,
            unmatched_user_ids=[a.user_id for a in self._singles[s_cursor:]],
            unmatched_buddy_ids=[a.buddy_id for a in self._buddies[b_cursor:]],
        )
