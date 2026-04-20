from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.domain.repositories import IUserRepository
from destination_recommender.domain.service import IDestinationRecommendService


class RecommendDestinationUseCase:
    def __init__(
        self,
        user_repository: IUserRepository,
        destination_recommend_service: IDestinationRecommendService,
    ) -> None:
        self._user_repository = user_repository
        self._destination_recommend_service = destination_recommend_service

    def recommend(self, party_id: str) -> list[Destination]:
        users: list[User] = self._user_repository.get_users_by_party_id(party_id)
        if not users:
            raise ValueError("users are not found")

        recommended_destinations: list[Destination] = self._destination_recommend_service.recommend(users)
        return recommended_destinations
