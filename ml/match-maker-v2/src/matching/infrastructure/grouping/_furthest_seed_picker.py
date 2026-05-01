from __future__ import annotations

from collections.abc import Set as AbstractSet

from matching.infrastructure.grouping._pairwise_distance_matrix import PairwiseDistanceMatrix


class FurthestSeedPicker:
    def pick(self, available: AbstractSet[int], matrix: PairwiseDistanceMatrix) -> int:
        if not available:
            raise ValueError("FurthestSeedPicker.pick: available is empty")
        if len(available) == 1:
            return next(iter(available))
        best_idx: int | None = None
        best_min_distance = -1.0
        for i in sorted(available):
            min_d = matrix.min_distance_to_set(i, available)
            if min_d > best_min_distance:
                best_min_distance = min_d
                best_idx = i
        assert best_idx is not None
        return best_idx
