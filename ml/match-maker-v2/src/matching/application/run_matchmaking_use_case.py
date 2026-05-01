from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass
from dataclasses import field
from datetime import datetime

from matching.application._classified_users import ClassifiedUsers
from matching.application._region_split import RegionSplit
from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.ids import Party
from matching.domain.model.matching_result import MatchingResult
from matching.domain.model.region import Region
from matching.domain.model.user_id import UserId
from matching.domain.repository.user_repository import UserRepository
from matching.domain.service.grouping_algorithm import GroupingAlgorithm
from matching.logger import get_logger

_UNKNOWN_ALGORITHM = "unknown"
_logger = get_logger(__name__)


@dataclass(frozen=True, slots=True)
class _GroupingOutcome:
    """全 region 分の grouping を集約した結果。"""

    parties: list[Party] = field(default_factory=list)
    unmatched_user_ids: list[UserId] = field(default_factory=list)
    unmatched_buddy_ids: list[BuddyId] = field(default_factory=list)


class RunMatchmakingUseCase:
    """region 制約付きでマッチング 1 リクエストを実行する。"""

    def __init__(
        self,
        repository: UserRepository,
        grouping: GroupingAlgorithm,
        regions: Sequence[Region],
        algorithm_name: str = _UNKNOWN_ALGORITHM,
    ) -> None:
        self._repository = repository
        self._grouping = grouping
        self._regions = regions
        self._algorithm_name = algorithm_name

    def execute(
        self,
        user_ids: Sequence[UserId],
        as_of: datetime,
        buddies: Sequence[Buddy] = (),
    ) -> MatchingResult:
        all_user_ids = [*user_ids, *(uid for b in buddies for uid in b.user_ids)]
        users = self._repository.find_in_regions(all_user_ids, self._regions, as_of)

        classified = ClassifiedUsers.build(user_ids, buddies, users)
        split = RegionSplit.from_classified(classified)

        outcome = self._run_grouping_per_region(split, as_of)

        result = _build_final_result(classified, split, outcome)
        self._log_completed(result, classified)
        return result

    def _run_grouping_per_region(self, split: RegionSplit, as_of: datetime) -> _GroupingOutcome:
        parties: list[Party] = []
        unmatched_user_ids: list[UserId] = []
        unmatched_buddy_ids: list[BuddyId] = []
        for region_id in split.ordered_region_ids():
            region_users = split.users_per_region.get(region_id, {})
            region_buddies = split.buddies_per_region.get(region_id, [])
            region_result = self._grouping.group(region_users, as_of, region_buddies)
            parties.extend(region_result.parties)
            unmatched_user_ids.extend(region_result.unmatched_user_ids)
            unmatched_buddy_ids.extend(region_result.unmatched_buddy_ids)
        return _GroupingOutcome(
            parties=parties,
            unmatched_user_ids=unmatched_user_ids,
            unmatched_buddy_ids=unmatched_buddy_ids,
        )

    def _log_completed(self, result: MatchingResult, classified: ClassifiedUsers) -> None:
        num_parties = len(result.parties)
        num_matched = sum(len(p) for p in result.parties)
        num_unmatched = len(result.unmatched_user_ids) + len(result.unmatched_buddy_ids)
        num_invalid = len(classified.invalid_user_ids) + len(classified.invalid_buddy_ids)
        _logger.info(
            f"matching_completed algorithm={self._algorithm_name} parties={num_parties} "
            f"matched={num_matched} unmatched={num_unmatched} invalid={num_invalid}"
        )


def _build_final_result(
    classified: ClassifiedUsers,
    split: RegionSplit,
    outcome: _GroupingOutcome,
) -> MatchingResult:
    final_unmatched_users = classified.invalid_user_ids + outcome.unmatched_user_ids
    final_unmatched_buddies = (
        classified.invalid_buddy_ids + split.region_unmatched_buddy_ids + outcome.unmatched_buddy_ids
    )
    return MatchingResult(
        parties=outcome.parties,
        unmatched_user_ids=final_unmatched_users,
        unmatched_buddy_ids=final_unmatched_buddies,
    )
