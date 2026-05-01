from __future__ import annotations

from collections.abc import Mapping
from datetime import datetime

from matching.domain.model.atom import Atom
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.domain.service.distance_policy import DistancePolicy
from matching.domain.service.encounter_policy import EncounterPolicy


class EncounterAwareDistancePolicy(DistancePolicy):
    """`DistancePolicy` を encounter 履歴で重み付けする実装。

        eff(a, b) = base.distance_meters(a, b) × (1 + α × avg_pairwise_encounter_weight)

    特徴:
        - encounter が 1 件もない場合は base と完全一致 (= 後方互換)
        - α=0 でも base と完全一致 (= 機能 OFF できる)
        - buddy atom (= user_ids が複数) のときは、両 atom 間の全ユーザー組合せを取り、
        `EncounterPolicy.weight` の平均を取る (atom サイズ非依存にするため)
    """

    def __init__(
        self,
        base: DistancePolicy,
        encounter_policy: EncounterPolicy,
        alpha: float,
        users: Mapping[UserId, User],
        as_of: datetime,
    ) -> None:
        if alpha < 0:
            raise ValueError("alpha must be >= 0")
        self._base = base
        self._encounter_policy = encounter_policy
        self._alpha = alpha
        self._users = users
        self._as_of = as_of

    def distance_meters(self, a: Atom, b: Atom) -> float:
        base = self._base.distance_meters(a, b)
        if self._alpha == 0.0:
            return base
        avg_encounter = self._average_encounter_weight(a, b)
        if avg_encounter == 0.0:
            return base
        return base * (1.0 + self._alpha * avg_encounter)

    def _average_encounter_weight(self, a: Atom, b: Atom) -> float:
        pair_count = 0
        weight_sum = 0.0
        for ua in a.user_ids:
            for ub in b.user_ids:
                pair_count += 1
                weight_sum += self._pair_weight(ua, ub)
        if pair_count == 0:
            return 0.0
        return weight_sum / pair_count

    def _pair_weight(self, a: UserId, b: UserId) -> float:
        user_a = self._users.get(a)
        if user_a is None:
            return 0.0
        encounters = user_a.past_encounters_with(b)
        if not encounters:
            return 0.0
        return self._encounter_policy.weight(encounters, self._as_of)
