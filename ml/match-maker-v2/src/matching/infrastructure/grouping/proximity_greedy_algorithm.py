from __future__ import annotations

from collections.abc import Mapping
from collections.abc import Sequence
from datetime import datetime

from matching.domain.model.atom import Atom
from matching.domain.model.buddy import Buddy
from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.matching_result import MatchingResult
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.domain.service.distance_policy import DistancePolicyFactory
from matching.domain.service.grouping_algorithm import GroupingAlgorithm
from matching.infrastructure.grouping._furthest_seed_picker import FurthestSeedPicker
from matching.infrastructure.grouping._grouping_execution import _GroupingExecution
from matching.infrastructure.grouping._pairwise_distance_matrix import PairwiseDistanceMatrix
from matching.infrastructure.grouping._party_size_planner import PartySizePlanner
from matching.infrastructure.grouping._team_grower import TeamGrower


class ProximityGreedyAlgorithm(GroupingAlgorithm):
    def __init__(self, distance_policy_factory: DistancePolicyFactory) -> None:
        self._distance_policy_factory = distance_policy_factory
        self._seed_picker = FurthestSeedPicker()
        self._team_grower = TeamGrower(min_size=MIN_SIZE, max_size=MAX_SIZE)
        self._size_planner = PartySizePlanner()

    def group(
        self,
        users: Mapping[UserId, User],
        as_of: datetime,
        buddies: Sequence[Buddy] = (),
    ) -> MatchingResult:
        atoms = self._build_atoms(users, buddies)
        if not atoms:
            return MatchingResult()
        total_people = sum(atom.people_count for atom in atoms)
        size_plan = self._size_planner.plan(total_people)
        distance_policy = self._distance_policy_factory(users, as_of)
        matrix = PairwiseDistanceMatrix.compute(atoms, distance_policy)
        execution = _GroupingExecution(
            atoms=atoms,
            matrix=matrix,
            seed_picker=self._seed_picker,
            team_grower=self._team_grower,
            size_plan=size_plan,
        )
        return execution.run()

    def _build_atoms(
        self,
        users: Mapping[UserId, User],
        buddies: Sequence[Buddy],
    ) -> list[Atom]:
        """buddy を 1 atom (中点 + people=2) として、それ以外を single atom として束ねる。"""
        buddy_user_ids: set[UserId] = set()
        atoms: list[Atom] = []
        for buddy in buddies:
            atoms.append(Atom.from_buddy(buddy, users))
            buddy_user_ids.update(buddy.user_ids)
        for uid, user in users.items():
            if uid in buddy_user_ids:
                continue
            atoms.append(Atom.from_single(user))
        return atoms
