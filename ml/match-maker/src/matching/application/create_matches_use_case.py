import logging
from collections.abc import Sequence
from datetime import datetime

from matching.application.grouping_algorithm_port import GroupingAlgorithm
from matching.domain.model.ids import Party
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
    ) -> tuple[list[Party], list[UserId]]:
        candidates = self._repository.get_candidates(user_ids, as_of)

        valid_candidates: dict[UserId, MatchCandidate] = {}
        invalid_ids: list[UserId] = []
        for uid in user_ids:
            candidate = candidates.get(uid)
            if candidate is None or not candidate.is_valid_for_scoring:
                invalid_ids.append(uid)
            else:
                valid_candidates[uid] = candidate

        parties, unmatched_by_grouping = self._grouping.group(valid_candidates, as_of)

        self._log_party_harmonies(parties, valid_candidates, as_of)

        unmatched = list(invalid_ids) + list(unmatched_by_grouping)
        self._log_matching_summary(parties, unmatched, invalid_ids, unmatched_by_grouping)

        return parties, unmatched

    def _log_party_harmonies(
        self,
        parties: list[Party],
        valid_candidates: dict[UserId, MatchCandidate],
        as_of: datetime,
    ) -> None:
        """各 party の harmony score を INFO で log する (observability)。"""
        for party in parties:
            party_members = [valid_candidates[uid] for uid in party.members]
            score = self._harmony.calc_harmony(party_members, as_of).value
            _logger.info(
                "party_created size=%d harmony=%.4f algorithm=%s",
                len(party),
                score,
                self._algorithm_name,
                extra={
                    "event": "party_created",
                    "algorithm": self._algorithm_name,
                    "party_size": len(party),
                    "harmony": score,
                },
            )

    def _log_matching_summary(
        self,
        parties: list[Party],
        unmatched: list[UserId],
        invalid_ids: list[UserId],
        unmatched_by_grouping: list[UserId],
    ) -> None:
        num_matched = sum(len(p) for p in parties)
        _logger.info(
            "matching_completed parties=%d matched=%d unmatched=%d (invalid=%d, leftover=%d) algorithm=%s",
            len(parties),
            num_matched,
            len(unmatched),
            len(invalid_ids),
            len(unmatched_by_grouping),
            self._algorithm_name,
            extra={
                "event": "matching_completed",
                "algorithm": self._algorithm_name,
                "num_parties": len(parties),
                "num_matched": num_matched,
                "num_unmatched": len(unmatched),
                "num_invalid_candidate": len(invalid_ids),
                "num_grouping_leftover": len(unmatched_by_grouping),
            },
        )
