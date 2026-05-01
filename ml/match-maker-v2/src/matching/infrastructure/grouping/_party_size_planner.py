from __future__ import annotations

from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE


class PartySizePlanner:
    def plan(self, total_people: int) -> list[int]:
        """`total_people` から最適 size plan を返す。組めない場合は `[]`。"""
        if total_people < MIN_SIZE:
            return []
        for matched in range(total_people, MIN_SIZE - 1, -1):
            plans = self._enumerate_size_plans(matched)
            if not plans:
                continue
            plans.sort(
                key=lambda plan: (
                    -self._count_size(plan, 4),
                    -self._count_size(plan, 5),
                    self._count_size(plan, 6),
                )
            )
            return plans[0]
        return []

    @staticmethod
    def _enumerate_size_plans(matched_people: int) -> list[list[int]]:
        """{4, 5, 6} の和で `matched_people` を作る (順序を区別しない) 全パターンを返す。"""
        plans: list[list[int]] = []

        def dfs(remaining: int, current: list[int], min_size: int) -> None:
            if remaining == 0:
                plans.append(list(current))
                return
            for size in range(min_size, MAX_SIZE + 1):
                if remaining < size:
                    continue
                current.append(size)
                dfs(remaining - size, current, size)
                current.pop()

        dfs(matched_people, [], MIN_SIZE)
        return plans

    @staticmethod
    def _count_size(plan: list[int], size: int) -> int:
        return sum(1 for s in plan if s == size)
