from math import ceil


class BuddyAllocator:
    """size_plan に従って各 party に充てる buddy 数を決定する solver。"""

    def solve(
        self,
        size_plan: list[int],
        available_singles: int,
        available_buddies: int,
    ) -> list[int] | None:
        """size_plan の各 party に充てる buddy 数を返す。

        制約:
          - size s の party には buddy を最大 s // 2 個まで詰められる
            (2 * b + singles == s なので b <= s // 2)
          - 全体で b <= available_buddies
          - 残った枠を埋めるために必要な singles (matched_people - 2 * sum(b)) <= available_singles

        feasible でなければ None。feasible なら可能な限り buddy を多く詰めた配分を返す。
        """
        capacity = self._per_party_capacity(size_plan)
        total_buddies = self._max_feasible_buddies(
            size_plan=size_plan,
            available_singles=available_singles,
            available_buddies=available_buddies,
            capacity=capacity,
        )
        if total_buddies is None:
            return None
        return self._distribute_to_largest_capacity_first(capacity, total_buddies)

    @staticmethod
    def _per_party_capacity(size_plan: list[int]) -> list[int]:
        return [s // 2 for s in size_plan]

    @staticmethod
    def _max_feasible_buddies(
        size_plan: list[int],
        available_singles: int,
        available_buddies: int,
        capacity: list[int],
    ) -> int | None:
        """全体の buddy 配分数 b_total が取り得る範囲を計算し、b_max を返す。

        b_total の範囲:
          - b_min: singles 不足を補うため必要な最小値
                  (matched_people - 2*b <= available_singles ⇒ b >= ceil((matched - singles)/2))
          - b_max: buddy 在庫と party 容量の min

        feasible なら b_max を採用する。「最大値」を返すのは、
        余った buddy が unmatched になるのを避けるため。
        """
        matched_people = sum(size_plan)
        b_min = max(0, ceil((matched_people - available_singles) / 2))
        b_max = min(available_buddies, sum(capacity))
        if b_min > b_max:
            return None
        return b_max

    @staticmethod
    def _distribute_to_largest_capacity_first(capacity: list[int], total_buddies: int) -> list[int]:
        """capacity の大きい party から greedy に buddy を詰める。

        `total_buddies <= sum(capacity)` が前提なので、必ず使い切れる。
        """
        allocation = [0] * len(capacity)
        order = sorted(range(len(capacity)), key=lambda i: -capacity[i])
        remaining = total_buddies
        for i in order:
            take = min(capacity[i], remaining)
            allocation[i] = take
            remaining -= take
        assert remaining == 0
        return allocation
