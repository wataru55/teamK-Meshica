from datetime import datetime
from typing import Protocol

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User


class IDestinationRecommendService(Protocol):
    """目的地レコメンドのオーケストレーションを定義するインターフェース"""

    def recommend(
        self,
        party_id: str,
        users: list[User],
        start_at: datetime | None = None,
        end_at: datetime | None = None,
        price_level: int | None = None,
        max_destination_count: int | None = None,
        excluded_destination_names: list[str] | None = None,
    ) -> list[Destination]:
        """与えられたユーザー群と検索条件に対する目的地をレコメンドする"""
        raise NotImplementedError
