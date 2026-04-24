import random
from collections.abc import Callable
from collections.abc import Mapping
from dataclasses import dataclass
from datetime import datetime
from itertools import combinations

from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.ids import Party
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.service.compatibility_scoring import CompatibilityScoringService


@dataclass(frozen=True, slots=True)
class GreedyPolicy:
    shortlist_margin: float = 0.05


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
    ) -> tuple[list[Party], list[UserId]]:
        all_ids = list(candidates.keys())
        if len(all_ids) < MIN_SIZE:
            return [], list(all_ids)

        rng = self._rng_factory()
        pair_scores = self._precompute_pair_scores(candidates, as_of)
        groups, leftover = self._build_initial_groups(all_ids, pair_scores, rng)

        parties = [Party.from_user_ids(g) for g in groups]
        unmatched = sorted(leftover, key=lambda u: u.value)
        return parties, unmatched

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
        """シードペアを起点に、``group`` の限界人数 (``MAX_SIZE``) まで欲張りに候補を追加する。

        各ステップで「``group`` に追加したときの限界効用 (marginal utility)」が最大の候補を選び、
        ``shortlist_margin`` 以内に収まる同点候補の中から RNG でタイブレークする。
        ``MIN_SIZE`` 未満の間は無条件に追加し、``MIN_SIZE`` 以降は
        「限界効用が正」または「残りが ``MIN_SIZE`` 未満で実現可能性を優先」する場合のみ追加する。
        """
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
