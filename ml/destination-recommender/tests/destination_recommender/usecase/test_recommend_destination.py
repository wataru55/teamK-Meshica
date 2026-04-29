from datetime import UTC
from datetime import datetime

import pytest

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.usecase.recommend_destination import RecommendDestinationUseCase


def _destination(name: str = "渋谷カフェ") -> Destination:
    return Destination(
        rank=1,
        name=name,
        latitude=35.0,
        longitude=139.0,
        url="https://example.com",
        opening_hours=None,
        rating=None,
        rating_count=None,
        review=None,
    )


class FakeUserRepository:
    def __init__(self, users: list[User]) -> None:
        self.received_party_id: str | None = None
        self._users = users

    def get_users_by_party_id(self, party_id: str) -> list[User]:
        self.received_party_id = party_id
        return self._users


class FakeDestinationRecommendService:
    def __init__(self, destinations: list[Destination]) -> None:
        self.received_args: tuple[str, list[User]] | None = None
        self.received_kwargs: dict | None = None
        self._destinations = destinations

    def recommend(
        self,
        party_id: str,
        users: list[User],
        **kwargs,
    ) -> list[Destination]:
        self.received_args = (party_id, users)
        self.received_kwargs = kwargs
        return self._destinations


class TestRecommendDestinationUseCase:
    def test_recommend_fetches_users_and_delegates(self) -> None:
        """[正常系] ユーザー取得後に推薦する"""
        users = [User(id="user-1", bio="カフェが好き", latitude=35.0, longitude=139.0)]
        repository = FakeUserRepository(users)
        service = FakeDestinationRecommendService([_destination()])
        use_case = RecommendDestinationUseCase(repository, service)
        start_at = datetime(2026, 4, 28, 3, 0, tzinfo=UTC)
        end_at = datetime(2026, 4, 28, 4, 0, tzinfo=UTC)

        destinations = use_case.recommend(
            "party-1",
            start_at=start_at,
            end_at=end_at,
            price_level=2,
            max_destination_count=3,
            excluded_destination_names=["渋谷ラーメン"],
        )

        assert destinations == [_destination()]
        assert repository.received_party_id == "party-1"
        assert service.received_args == ("party-1", users)
        assert service.received_kwargs == {
            "start_at": start_at,
            "end_at": end_at,
            "price_level": 2,
            "max_destination_count": 3,
            "excluded_destination_names": ["渋谷ラーメン"],
        }

    def test_recommend_rejects_empty_users(self) -> None:
        """[異常系] ユーザーなしはエラーにする"""
        repository = FakeUserRepository([])
        service = FakeDestinationRecommendService([_destination()])
        use_case = RecommendDestinationUseCase(repository, service)

        with pytest.raises(ValueError, match="users are not found"):
            use_case.recommend("party-1")

        assert service.received_args is None
