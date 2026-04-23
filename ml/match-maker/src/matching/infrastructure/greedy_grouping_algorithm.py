import random
from collections.abc import Callable
from collections.abc import Mapping
from collections.abc import Sequence
from dataclasses import dataclass
from datetime import datetime
from itertools import combinations
from itertools import permutations

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.service.compatibility_scoring import CompatibilityScoringService


@dataclass(frozen=True, slots=True)
class GreedyPolicy:
    shortlist_margin: float = 0.05
    local_improvement_accept_delta: float = 0.01
    local_improvement_tie_epsilon: float = 1e-6
    local_improvement_max_tries_cap: int = 200


DEFAULT_GREEDY_POLICY = GreedyPolicy()

PairKey = frozenset[UserId]
PairScoreMap = dict[PairKey, float]


def _key(a: UserId, b: UserId) -> PairKey:
    return frozenset({a, b})


class GreedyGroupingAlgorithm:
    def __init__(
        self,
        compatibility: CompatibilityScoringService,
        policy: GreedyPolicy = DEFAULT_GREEDY_POLICY,
        rng_factory: Callable[[], random.Random] | None = None,
    ) -> None:
        self._compatibility = compatibility
        self._policy = policy
        self._rng_factory = rng_factory or random.Random

    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> GroupingResult:
        unmatched_buddy_ids = [bg.buddy_id for bg in buddy_groups]

        all_ids = list(candidates.keys())
        if len(all_ids) < MIN_SIZE:
            return GroupingResult(
                parties=[],
                unmatched_user_ids=list(all_ids),
                unmatched_buddy_ids=unmatched_buddy_ids,
            )

        rng = self._rng_factory()
        pair_scores = self._precompute_pair_scores(candidates, as_of)
        groups, leftover = self._build_initial_groups(all_ids, pair_scores, rng)
        groups = self._local_improvement(groups, candidates, pair_scores, m=len(all_ids))

        parties = [sorted(g, key=lambda u: u.value) for g in groups]
        unmatched = sorted(leftover, key=lambda u: u.value)
        return GroupingResult(
            parties=parties,
            unmatched_user_ids=unmatched,
            unmatched_buddy_ids=unmatched_buddy_ids,
        )

    def _precompute_pair_scores(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,
    ) -> PairScoreMap:
        ids = sorted(candidates.keys(), key=lambda u: u.value)
        scores: PairScoreMap = {}
        for a, b in combinations(ids, 2):
            s = self._compatibility.score(candidates[a], candidates[b], as_of).value
            scores[_key(a, b)] = s
        return scores

    def _build_initial_groups(
        self,
        all_ids: list[UserId],
        pair_scores: PairScoreMap,
        rng: random.Random,
    ) -> tuple[list[list[UserId]], list[UserId]]:
        remaining: set[UserId] = set(all_ids)
        groups: list[list[UserId]] = []

        while len(remaining) >= MIN_SIZE:
            seed_a, seed_b = self._choose_seed_pair(remaining, pair_scores, rng)
            group = [seed_a, seed_b]
            remaining.remove(seed_a)
            remaining.remove(seed_b)

            self._greedy_expand(group, remaining, pair_scores, rng)
            groups.append(group)

        leftover = sorted(remaining, key=lambda u: u.value)
        return groups, leftover

    def _choose_seed_pair(
        self,
        remaining: set[UserId],
        pair_scores: PairScoreMap,
        rng: random.Random,
    ) -> tuple[UserId, UserId]:
        margin = self._policy.shortlist_margin
        shortlist_by_user: dict[UserId, list[UserId]] = {}
        best_by_user: dict[UserId, float] = {}
        for u in remaining:
            others = [v for v in remaining if v != u]
            scored = [(v, pair_scores[_key(u, v)]) for v in others]
            best = max(s for _, s in scored)
            shortlist = [v for v, s in scored if s >= best - margin]
            shortlist_by_user[u] = shortlist
            best_by_user[u] = best

        seed = min(
            remaining,
            key=lambda u: (len(shortlist_by_user[u]), best_by_user[u], u.value),
        )
        partner_shortlist = sorted(shortlist_by_user[seed], key=lambda v: v.value)
        partner = rng.choice(partner_shortlist)
        return seed, partner

    def _greedy_expand(
        self,
        group: list[UserId],
        remaining: set[UserId],
        pair_scores: PairScoreMap,
        rng: random.Random,
    ) -> None:
        margin = self._policy.shortlist_margin
        while len(group) < MAX_SIZE and remaining:
            marginals = {c: self._marginal_utility(c, group, pair_scores) for c in remaining}
            best = max(marginals.values())
            shortlist = sorted(
                (c for c, m in marginals.items() if m >= best - margin),
                key=lambda u: u.value,
            )
            pick = rng.choice(shortlist)

            if len(group) < MIN_SIZE:
                group.append(pick)
                remaining.remove(pick)
                continue

            feasibility_forced = 0 < len(remaining) < MIN_SIZE
            if best > 0 or feasibility_forced:
                group.append(pick)
                remaining.remove(pick)
            else:
                break

    def _local_improvement(
        self,
        groups: list[list[UserId]],
        candidates: Mapping[UserId, MatchCandidate],
        pair_scores: PairScoreMap,
        m: int,
    ) -> list[list[UserId]]:
        if len(groups) < 2:
            return groups

        max_tries = min(self._policy.local_improvement_max_tries_cap, 2 * m)
        tries = 0
        while tries < max_tries:
            accepted = 0

            for i, j in combinations(range(len(groups)), 2):
                if tries >= max_tries:
                    return groups
                accepted_here, tries = self._try_swaps_between(groups, i, j, candidates, pair_scores, tries, max_tries)
                accepted += accepted_here

            for i, j in permutations(range(len(groups)), 2):
                if tries >= max_tries:
                    return groups
                if len(groups[i]) <= MIN_SIZE or len(groups[j]) >= MAX_SIZE:
                    continue
                accepted_here, tries = self._try_moves_from(groups, i, j, candidates, pair_scores, tries, max_tries)
                accepted += accepted_here

            if accepted == 0:
                break

        return groups

    def _try_swaps_between(
        self,
        groups: list[list[UserId]],
        i: int,
        j: int,
        candidates: Mapping[UserId, MatchCandidate],
        pair_scores: PairScoreMap,
        tries: int,
        max_tries: int,
    ) -> tuple[int, int]:
        accepted = 0
        for a in list(groups[i]):
            for b in list(groups[j]):
                if tries >= max_tries:
                    return accepted, tries
                tries += 1
                if a not in groups[i] or b not in groups[j]:
                    continue
                delta_utility = self._swap_delta_utility(groups[i], groups[j], a, b, pair_scores)
                delta_dept = self._swap_delta_same_dept(groups[i], groups[j], a, b, candidates)
                if self._accept(delta_utility, delta_dept):
                    groups[i][groups[i].index(a)] = b
                    groups[j][groups[j].index(b)] = a
                    accepted += 1
        return accepted, tries

    def _try_moves_from(
        self,
        groups: list[list[UserId]],
        i: int,
        j: int,
        candidates: Mapping[UserId, MatchCandidate],
        pair_scores: PairScoreMap,
        tries: int,
        max_tries: int,
    ) -> tuple[int, int]:
        accepted = 0
        for a in list(groups[i]):
            if tries >= max_tries:
                return accepted, tries
            tries += 1
            if len(groups[i]) <= MIN_SIZE or len(groups[j]) >= MAX_SIZE:
                break
            if a not in groups[i]:
                continue
            delta_utility = self._move_delta_utility(groups[i], groups[j], a, pair_scores)
            delta_dept = self._move_delta_same_dept(groups[i], groups[j], a, candidates)
            if self._accept(delta_utility, delta_dept):
                groups[i].remove(a)
                groups[j].append(a)
                accepted += 1
        return accepted, tries

    def _accept(self, delta_utility: float, delta_dept: int) -> bool:
        if delta_utility >= self._policy.local_improvement_accept_delta:
            return True
        tie = abs(delta_utility) <= self._policy.local_improvement_tie_epsilon
        return tie and delta_dept < 0

    @staticmethod
    def _sum_pairs(group: list[UserId], pair_scores: PairScoreMap) -> float:
        if len(group) < 2:
            return 0.0
        return sum(pair_scores[_key(a, b)] for a, b in combinations(group, 2))

    def _group_utility(self, group: list[UserId], pair_scores: PairScoreMap) -> float:
        n = len(group)
        if n < 2:
            return 0.0
        pair_count = n * (n - 1) // 2
        return self._sum_pairs(group, pair_scores) / pair_count

    def _marginal_utility(
        self,
        c: UserId,
        group: list[UserId],
        pair_scores: PairScoreMap,
    ) -> float:
        u_before = self._group_utility(group, pair_scores)
        extended = [*group, c]
        u_after = self._group_utility(extended, pair_scores)
        return u_after - u_before

    def _swap_delta_utility(
        self,
        g_i: list[UserId],
        g_j: list[UserId],
        a: UserId,
        b: UserId,
        pair_scores: PairScoreMap,
    ) -> float:
        before = self._group_utility(g_i, pair_scores) + self._group_utility(g_j, pair_scores)
        new_i = [b if x == a else x for x in g_i]
        new_j = [a if x == b else x for x in g_j]
        after = self._group_utility(new_i, pair_scores) + self._group_utility(new_j, pair_scores)
        return after - before

    def _move_delta_utility(
        self,
        g_src: list[UserId],
        g_dst: list[UserId],
        a: UserId,
        pair_scores: PairScoreMap,
    ) -> float:
        before = self._group_utility(g_src, pair_scores) + self._group_utility(g_dst, pair_scores)
        new_src = [x for x in g_src if x != a]
        new_dst = [*g_dst, a]
        after = self._group_utility(new_src, pair_scores) + self._group_utility(new_dst, pair_scores)
        return after - before

    @staticmethod
    def _same_dept_pair_count(
        group: list[UserId],
        candidates: Mapping[UserId, MatchCandidate],
    ) -> int:
        count = 0
        for a, b in combinations(group, 2):
            dept_a = candidates[a].leaf_department_id
            dept_b = candidates[b].leaf_department_id
            if dept_a is not None and dept_a == dept_b:
                count += 1
        return count

    def _swap_delta_same_dept(
        self,
        g_i: list[UserId],
        g_j: list[UserId],
        a: UserId,
        b: UserId,
        candidates: Mapping[UserId, MatchCandidate],
    ) -> int:
        before = self._same_dept_pair_count(g_i, candidates) + self._same_dept_pair_count(g_j, candidates)
        new_i = [b if x == a else x for x in g_i]
        new_j = [a if x == b else x for x in g_j]
        after = self._same_dept_pair_count(new_i, candidates) + self._same_dept_pair_count(new_j, candidates)
        return after - before

    def _move_delta_same_dept(
        self,
        g_src: list[UserId],
        g_dst: list[UserId],
        a: UserId,
        candidates: Mapping[UserId, MatchCandidate],
    ) -> int:
        before = self._same_dept_pair_count(g_src, candidates) + self._same_dept_pair_count(g_dst, candidates)
        new_src = [x for x in g_src if x != a]
        new_dst = [*g_dst, a]
        after = self._same_dept_pair_count(new_src, candidates) + self._same_dept_pair_count(new_dst, candidates)
        return after - before
