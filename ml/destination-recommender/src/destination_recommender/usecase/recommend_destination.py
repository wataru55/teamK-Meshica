from datetime import datetime

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.domain.repositories import IUserRepository
from destination_recommender.domain.service import IDestinationRecommendService


class RecommendDestinationUseCase:
    """ユーザー取得と目的地推薦を調停する"""

    def __init__(
        self,
        user_repository: IUserRepository,
        destination_recommend_service: IDestinationRecommendService,
    ) -> None:
        """リポジトリと推薦サービスでユースケースを初期化する"""
        self._user_repository = user_repository
        self._destination_recommend_service = destination_recommend_service

    def recommend(
        self,
        party_id: str,
        start_at: datetime | None = None,
        end_at: datetime | None = None,
        price_level: int | None = None,
        max_destination_count: int | None = None,
        excluded_destination_names: list[str] | None = None,
    ) -> list[Destination]:
        """指定パーティーと検索条件に対する目的地を推薦する"""
        users: list[User] = self._user_repository.get_users_by_party_id(party_id)
        if not users:
            raise ValueError("users are not found")

        recommended_destinations: list[Destination] = self._destination_recommend_service.recommend(
            party_id,
            users,
            start_at=start_at,
            end_at=end_at,
            price_level=price_level,
            max_destination_count=max_destination_count,
            excluded_destination_names=excluded_destination_names,
        )
        return recommended_destinations
