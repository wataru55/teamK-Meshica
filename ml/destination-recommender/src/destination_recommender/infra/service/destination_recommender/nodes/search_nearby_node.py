from __future__ import annotations

from destination_recommender.domain.entities import Destination
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationStateUpdate
from destination_recommender.infra.service.destination_recommender.tools.search_nearby import ISearchNearby
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class SearchNearbyNode:
    """単一 food type の近傍検索を担当する node を表す"""

    def __init__(self, search_nearby: ISearchNearby, radius: float) -> None:
        """近傍検索 node に必要な依存を初期化する"""
        self._search_nearby = search_nearby
        self._radius = radius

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
        """単一 food type の近傍検索を実行する"""
        center_latitude = state["center_latitude"]
        center_longitude = state["center_longitude"]
        food_type = state["food_type"]
        if center_latitude is None or center_longitude is None:
            raise ValueError("center coordinates are required before nearby search")
        if food_type is None:
            raise ValueError("food_type is required before nearby search")

        destinations = self._search_nearby.search_nearby(
            center_latitude=center_latitude,
            center_longitude=center_longitude,
            radius_meters=self._radius,
            include_food_types=[food_type],
            start_at=state["start_at"],
            end_at=state["end_at"],
            max_price_level=state["price_level"],
        )
        candidates = [
            self._copy_destination(destination, rank) for rank, destination in enumerate(destinations, start=1)
        ]
        first_candidate_name = candidates[0].name if candidates else None
        logger.info(
            f"SearchNearbyNode completed: party_id={state['party_id']}, len(candidates)={len(candidates)}, "
            f"first_candidate_name={first_candidate_name}"
        )
        return {"candidates": candidates}
