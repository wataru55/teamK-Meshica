from __future__ import annotations

from typing import cast

from langgraph.types import Overwrite

from destination_recommender.domain.entities import Destination
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class DestinationCandidatesDedupeNode:
    """候補となっている目的地一覧の重複排除を担当するノード"""

    def run(self, state: SearchNearbyDestinationState) -> SearchNearbyDestinationState:
        """候補となっている目的地一覧の重複を排除する

        Parameters
        ----------
        state: SearchNearbyDestinationState
            入力ステートオブジェクト

        Returns
        -------
        SearchNearbyDestinationState
            出力ステートオブジェクト
        """
        merged_candidates: list[Destination] = []
        seen_destination_names: set[str] = set()
        for candidate in state["candidates"]:
            if candidate.name in seen_destination_names:
                continue
            merged_candidates.append(candidate)
            seen_destination_names.add(candidate.name)

        logger.info(
            f"DestinationCandidatesDedupeNode completed: party_id={state['party_id']}, "
            f"len(merged_candidates)={len(merged_candidates)}"
        )

        return cast(SearchNearbyDestinationState, {"candidates": Overwrite(merged_candidates)})
