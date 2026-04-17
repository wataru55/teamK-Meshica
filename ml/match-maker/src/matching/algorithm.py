import random
from abc import ABC
from abc import abstractmethod

from matching.config import MIN_SIZE
from matching.config import TARGET_SIZE


class MatchingAlgorithm(ABC):
    @abstractmethod
    def match(self, user_ids: list[str]) -> tuple[list[list[str]], list[str]]:
        ...


class RandomMatchingAlgorithm(MatchingAlgorithm):
    def __init__(
        self,
        target_size: int = TARGET_SIZE,
        min_size: int = MIN_SIZE,
    ) -> None:
        self.target_size = target_size
        self.min_size = min_size

    def match(self, user_ids: list[str]) -> tuple[list[list[str]], list[str]]:
        if len(user_ids) == 0:
            return [], []

        if len(user_ids) < self.min_size:
            return [], list(user_ids)

        shuffled = list(user_ids)
        random.shuffle(shuffled)

        num_groups = len(shuffled) // self.target_size
        remainder = len(shuffled) - num_groups * self.target_size

        # 余りがmin_size以上なら追加グループに入れる、未満なら既存グループに分散
        if remainder >= self.min_size:
            num_groups += 1

        base_size = len(shuffled) // num_groups
        extra = len(shuffled) % num_groups

        parties = []
        idx = 0
        for i in range(num_groups):
            size = base_size + (1 if i < extra else 0)
            parties.append(shuffled[idx : idx + size])
            idx += size

        return parties, []
