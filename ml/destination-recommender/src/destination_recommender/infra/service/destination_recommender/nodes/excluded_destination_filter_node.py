from __future__ import annotations

from typing import cast

from langgraph.types import Overwrite

from destination_recommender.domain.entities import Destination
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationStateUpdate
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class ExcludedDestinationFilterNode:
    """除外指定された目的地を候補一覧から取り除くノード"""

    def _normalize_name(self, destination_name: str) -> str:
        """目的地名の比較用表現を作る"""
        return destination_name.strip().casefold()

    def _copy_destination(self, destination: Destination, rank: int) -> Destination:
        """順位だけを更新した目的地オブジェクトを作る"""
        return Destination(
            rank=rank,
            name=destination.name,
            latitude=destination.latitude,
            longitude=destination.longitude,
            url=destination.url,
            opening_hours=destination.opening_hours,
            rating=destination.rating,
            rating_count=destination.rating_count,
            review=destination.review,
            place_id=destination.place_id,
            image_url=destination.image_url,
            photo_name=destination.photo_name,
        )

    def run(self, state: SearchNearbyDestinationState) -> SearchNearbyDestinationStateUpdate:
        """除外指定された目的地名に一致する候補を取り除く"""
        excluded_names = {
            self._normalize_name(destination_name) for destination_name in state["excluded_destination_names"]
        }
        if not excluded_names:
            return cast(SearchNearbyDestinationStateUpdate, {"candidates": Overwrite(state["candidates"])})

        candidates = [
            candidate
            for candidate in state["candidates"]
            if self._normalize_name(candidate.name) not in excluded_names
            and self._normalize_name(candidate.place_id) not in excluded_names
        ]
        filtered_candidates = [
            self._copy_destination(destination, rank) for rank, destination in enumerate(candidates, start=1)
        ]
        logger.info(
            f"ExcludedDestinationFilterNode completed: party_id={state['party_id']}, "
            f"before={len(state['candidates'])}, after={len(filtered_candidates)}, "
            f"excluded_destination_count={len(excluded_names)}"
        )
        return cast(SearchNearbyDestinationStateUpdate, {"candidates": Overwrite(filtered_candidates)})
