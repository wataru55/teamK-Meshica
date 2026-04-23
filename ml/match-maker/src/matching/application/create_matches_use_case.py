import logging
from collections.abc import Sequence
from datetime import datetime

from matching.application.grouping_algorithm_port import GroupingAlgorithm
from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.repository.match_candidate_repository import MatchCandidateRepository
from matching.domain.service.group_harmony import GroupHarmonyService

_logger = logging.getLogger(__name__)

_UNKNOWN_ALGORITHM = "unknown"


class CreateMatchesUseCase:
    def __init__(
        self,
        repository: MatchCandidateRepository,
        grouping: GroupingAlgorithm,
        harmony: GroupHarmonyService,
        algorithm_name: str = _UNKNOWN_ALGORITHM,
    ) -> None:
        self._repository = repository
        self._grouping = grouping
        self._harmony = harmony
        self._algorithm_name = algorithm_name

    def execute(
        self,
        user_ids: Sequence[UserId],
        as_of: datetime,
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> GroupingResult:
        all_user_ids = list(user_ids)
        for buddy_group in buddy_groups:
            all_user_ids.extend(buddy_group.user_ids)

        candidates = self._repository.get_candidates(all_user_ids, as_of)

        valid_single_candidates: dict[UserId, MatchCandidate] = {}
        valid_candidates_for_harmony: dict[UserId, MatchCandidate] = {}
        invalid_user_ids: list[UserId] = []

        for uid in user_ids:
            candidate = candidates.get(uid)
            if candidate is None or not candidate.is_valid_for_scoring:
                invalid_user_ids.append(uid)
                continue
            valid_single_candidates[uid] = candidate
            valid_candidates_for_harmony[uid] = candidate

        valid_buddy_groups: list[BuddyGroup] = []
        invalid_buddy_ids: list[BuddyId] = []

        for buddy_group in buddy_groups:
            buddy_candidates: list[MatchCandidate] = []
            for uid in buddy_group.user_ids:
                candidate = candidates.get(uid)
                if candidate is None or not candidate.is_valid_for_scoring:
                    invalid_buddy_ids.append(buddy_group.buddy_id)
                    buddy_candidates = []
                    break
                buddy_candidates.append(candidate)

            if not buddy_candidates:
                continue

            valid_buddy_groups.append(buddy_group)
            for candidate in buddy_candidates:
                valid_candidates_for_harmony[candidate.user_id] = candidate

        result = self._grouping.group(valid_single_candidates, as_of, valid_buddy_groups)

        self._log_party_harmonies(
            result.parties,
            valid_candidates_for_harmony,
            as_of,
            valid_buddy_groups,
        )

        final_result = GroupingResult(
            parties=result.parties,
            unmatched_user_ids=invalid_user_ids + list(result.unmatched_user_ids),
            unmatched_buddy_ids=invalid_buddy_ids + list(result.unmatched_buddy_ids),
        )
        self._log_matching_summary(
            final_result,
            invalid_user_ids,
            invalid_buddy_ids,
            result.unmatched_user_ids,
            result.unmatched_buddy_ids,
        )

        return final_result

    def _log_party_harmonies(
        self,
        parties: list[list[UserId]],
        valid_candidates: dict[UserId, MatchCandidate],
        as_of: datetime,
        buddy_groups: Sequence[BuddyGroup],
    ) -> None:
        """各 party の harmony score を INFO で log する (observability)。"""
        for party_uids in parties:
            party_members = [valid_candidates[uid] for uid in party_uids]
            score = self._harmony.harmony_of(party_members, as_of, buddy_groups).value
            _logger.info(
                "party_created size=%d harmony=%.4f algorithm=%s",
                len(party_uids),
                score,
                self._algorithm_name,
                extra={
                    "event": "party_created",
                    "algorithm": self._algorithm_name,
                    "party_size": len(party_uids),
                    "harmony": score,
                },
            )

    def _log_matching_summary(
        self,
        result: GroupingResult,
        invalid_user_ids: list[UserId],
        invalid_buddy_ids: list[BuddyId],
        unmatched_user_ids_by_grouping: list[UserId],
        unmatched_buddy_ids_by_grouping: list[BuddyId],
    ) -> None:
        num_matched = sum(len(p) for p in result.parties)
        num_unmatched_users = len(result.unmatched_user_ids)
        num_unmatched_buddies = len(result.unmatched_buddy_ids)
        _logger.info(
            "matching_completed parties=%d matched=%d unmatched_users=%d unmatched_buddies=%d "
            "(invalid_users=%d, invalid_buddies=%d, leftover_users=%d, leftover_buddies=%d) algorithm=%s",
            len(result.parties),
            num_matched,
            num_unmatched_users,
            num_unmatched_buddies,
            len(invalid_user_ids),
            len(invalid_buddy_ids),
            len(unmatched_user_ids_by_grouping),
            len(unmatched_buddy_ids_by_grouping),
            self._algorithm_name,
            extra={
                "event": "matching_completed",
                "algorithm": self._algorithm_name,
                "num_parties": len(result.parties),
                "num_matched": num_matched,
                "num_unmatched": num_unmatched_users,
                "num_unmatched_users": num_unmatched_users,
                "num_unmatched_buddies": num_unmatched_buddies,
                "num_invalid_candidate": len(invalid_user_ids),
                "num_invalid_buddy": len(invalid_buddy_ids),
                "num_grouping_leftover": len(unmatched_user_ids_by_grouping),
                "num_grouping_leftover_buddy": len(unmatched_buddy_ids_by_grouping),
            },
        )
