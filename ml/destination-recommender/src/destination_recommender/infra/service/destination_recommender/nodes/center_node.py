from __future__ import annotations

from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationStateUpdate
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class DestinationCenterNode:
    """ユーザー群の中心座標を計算するノード"""

    def run(self, state: SearchNearbyDestinationState) -> SearchNearbyDestinationStateUpdate:
        """ユーザー群の中心座標を計算する

        Parameters
        ----------
        state: SearchNearbyDestinationState
            入力ステートオブジェクト

        Returns
        -------
        SearchNearbyDestinationStateUpdate
            中心座標の更新
        """
        users = state["users"]
        center_latitude = sum(user.latitude for user in users) / len(users)
        center_longitude = sum(user.longitude for user in users) / len(users)

        logger.info(
            f"DestinationCenterNode completed: party_id={state['party_id']}, "
            f"center_latitude={center_latitude} center_longitude={center_longitude}"
        )

        return {"center_latitude": center_latitude, "center_longitude": center_longitude}
