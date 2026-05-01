from __future__ import annotations

from collections.abc import Sequence
from collections.abc import Set as AbstractSet

from matching.domain.model.atom import Atom
from matching.infrastructure.grouping._pairwise_distance_matrix import PairwiseDistanceMatrix


class TeamGrower:
    def __init__(self, min_size: int, max_size: int) -> None:
        if not 0 < min_size <= max_size:
            raise ValueError(f"invalid size constraints: min={min_size}, max={max_size}")
        self._min_size = min_size
        self._max_size = max_size

    def grow(
        self,
        seed_idx: int,
        target_people: int,
        atoms: Sequence[Atom],
        matrix: PairwiseDistanceMatrix,
        available: AbstractSet[int],
    ) -> list[int] | None:
        """`target_people` ぴったりを目指して chain を成長させる。"""
        if not 0 < target_people <= self._max_size:
            raise ValueError(f"invalid target_people: {target_people}")

        team: list[int] = [seed_idx]
        people = atoms[seed_idx].people_count

        while people < target_people:
            next_idx = self._pick_next(team, atoms, matrix, available, target_people)
            if next_idx is None:
                break
            team.append(next_idx)
            people += atoms[next_idx].people_count

        if people < self._min_size:
            return None
        return team

    def _pick_next(
        self,
        team: list[int],
        atoms: Sequence[Atom],
        matrix: PairwiseDistanceMatrix,
        available: AbstractSet[int],
        target_people: int,
    ) -> int | None:
        """team から見て最も近い candidate を、target を超え過ぎないように選ぶ。"""
        team_people = sum(atoms[i].people_count for i in team)
        candidates = sorted(available - set(team))
        if not candidates:
            return None

        within_target = self._best_by_max_distance(candidates, team, matrix, atoms, team_people, limit=target_people)
        if within_target is not None:
            return within_target
        return self._best_by_max_distance(candidates, team, matrix, atoms, team_people, limit=self._max_size)

    @staticmethod
    def _best_by_max_distance(
        candidates: list[int],
        team: list[int],
        matrix: PairwiseDistanceMatrix,
        atoms: Sequence[Atom],
        team_people: int,
        limit: int,
    ) -> int | None:
        team_set = set(team)
        best_idx: int | None = None
        best_max_distance = float("inf")
        for cand in candidates:
            if team_people + atoms[cand].people_count > limit:
                continue
            max_d = matrix.max_distance_to_set(cand, team_set)
            if max_d < best_max_distance:
                best_max_distance = max_d
                best_idx = cand
        return best_idx
