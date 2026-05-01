from __future__ import annotations

from collections.abc import Iterable
from collections.abc import Sequence
from dataclasses import dataclass

from matching.domain.model.atom import Atom
from matching.domain.service.distance_policy import DistancePolicy


@dataclass(frozen=True, slots=True)
class PairwiseDistanceMatrix:
    _matrix: tuple[tuple[float, ...], ...]

    @classmethod
    def compute(
        cls,
        atoms: Sequence[Atom],
        distance_policy: DistancePolicy,
    ) -> PairwiseDistanceMatrix:
        n = len(atoms)
        rows: list[tuple[float, ...]] = []
        for i in range(n):
            row: list[float] = []
            for j in range(n):
                if i == j:
                    row.append(0.0)
                elif j < i:
                    row.append(rows[j][i])
                else:
                    row.append(distance_policy.distance_meters(atoms[i], atoms[j]))
            rows.append(tuple(row))
        return cls(_matrix=tuple(rows))

    def __len__(self) -> int:
        return len(self._matrix)

    def distance(self, i: int, j: int) -> float:
        return self._matrix[i][j]

    def min_distance_to_set(self, i: int, indices: Iterable[int]) -> float:
        """`i` から `indices` 内 (i 自身は除外) の最小距離。"""

        candidates = [j for j in indices if j != i]
        if not candidates:
            return float("inf")
        return min(self._matrix[i][j] for j in candidates)

    def max_distance_to_set(self, i: int, indices: Iterable[int]) -> float:
        """`i` から `indices` 内 (i 自身は除外) の最大距離。"""

        candidates = [j for j in indices if j != i]
        if not candidates:
            return 0.0
        return max(self._matrix[i][j] for j in candidates)
