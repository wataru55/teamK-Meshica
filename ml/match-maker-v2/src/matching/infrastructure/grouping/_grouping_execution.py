from __future__ import annotations

from collections.abc import Sequence

from matching.domain.model.atom import Atom
from matching.domain.model.buddy import BuddyId
from matching.domain.model.ids import Party
from matching.domain.model.matching_result import MatchingResult
from matching.domain.model.user_id import UserId
from matching.infrastructure.grouping._furthest_seed_picker import FurthestSeedPicker
from matching.infrastructure.grouping._pairwise_distance_matrix import PairwiseDistanceMatrix
from matching.infrastructure.grouping._team_grower import TeamGrower


class _GroupingExecution:
    def __init__(
        self,
        atoms: Sequence[Atom],
        matrix: PairwiseDistanceMatrix,
        seed_picker: FurthestSeedPicker,
        team_grower: TeamGrower,
        size_plan: Sequence[int],
    ) -> None:
        self._atoms = atoms
        self._matrix = matrix
        self._seed_picker = seed_picker
        self._team_grower = team_grower
        self._size_plan = size_plan

    def run(self) -> MatchingResult:
        n = len(self._atoms)
        available: set[int] = set(range(n))

        if not self._size_plan:
            return self._build_result([], available)

        parties: list[Party] = []
        for target_size in self._size_plan:
            if not available:
                break
            seed = self._seed_picker.pick(available, self._matrix)
            team_indices = self._team_grower.grow(
                seed_idx=seed,
                target_people=target_size,
                atoms=self._atoms,
                matrix=self._matrix,
                available=available,
            )
            if team_indices is None:
                break
            parties.append(self._build_party(team_indices))
            available -= set(team_indices)

        return self._build_result(parties, available)

    def _build_party(self, team_indices: list[int]) -> Party:
        user_ids: list[UserId] = []
        for idx in team_indices:
            user_ids.extend(self._atoms[idx].user_ids)
        return Party.from_user_ids(user_ids)

    def _build_result(self, parties: list[Party], unmatched_atoms: set[int]) -> MatchingResult:
        unmatched_user_ids: list[UserId] = []
        unmatched_buddy_ids: list[BuddyId] = []
        for idx in unmatched_atoms:
            atom = self._atoms[idx]
            if atom.is_buddy:
                assert atom.buddy_id is not None
                unmatched_buddy_ids.append(atom.buddy_id)
            else:
                unmatched_user_ids.extend(atom.user_ids)
        return MatchingResult(
            parties=parties,
            unmatched_user_ids=unmatched_user_ids,
            unmatched_buddy_ids=unmatched_buddy_ids,
        )
