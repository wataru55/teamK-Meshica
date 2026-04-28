from collections import Counter
from collections.abc import Iterator

from matching.domain.model.group_size import MIN_SIZE


class PartySizePlanner:
    """`total_people` を許容 size の和に分解した計画 (= party size の multiset) を、
    優先度順の iterator として提供する。
    """

    _ALLOWED_SIZES: tuple[int, ...] = (4, 5, 6)

    def iter_plans(self, total_people: int) -> Iterator[list[int]]:
        """matched_people = total_people .. MIN_SIZE で降順に走査し、各レベル内を優先度順に yield する。

        呼び出し側は最初に feasibility が成立したものを採用すれば、
        モジュール冒頭の優先順位における最良 plan が得られる。
        """
        for matched_people in range(total_people, MIN_SIZE - 1, -1):
            plans = self._enumerate(matched_people)
            plans.sort(key=self._priority_key)
            yield from plans

    def _enumerate(self, matched_people: int) -> list[list[int]]:
        """`_ALLOWED_SIZES` の和で matched_people を作る (順序を区別しない) 全パターンを列挙する。"""
        plans: list[list[int]] = []

        def dfs(remaining: int, current: list[int], min_size: int) -> None:
            if remaining == 0:
                plans.append(list(current))
                return
            for size in self._ALLOWED_SIZES:
                if size < min_size or remaining < size:
                    continue
                current.append(size)
                dfs(remaining - size, current, size)
                current.pop()

        dfs(matched_people, [], MIN_SIZE)
        return plans

    @staticmethod
    def _priority_key(plan: list[int]) -> tuple[int, int, int]:
        counts = Counter(plan)
        return (-counts[4], -counts[5], counts[6])
