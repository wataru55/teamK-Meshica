from internal.destination_recommender.v1 import destination_recommender_pb2

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.infra.server import DestinationRecommenderServicer
from destination_recommender.usecase.recommend_destination import RecommendDestinationUseCase


class FakeUserRepository:
    def get_users_by_party_id(self, party_id: str) -> list[User]:
        return [User(id="user-1", bio="bio", latitude=35.0, longitude=139.0)]


class FakeDestinationRecommendService:
    def __init__(self) -> None:
        self.received_excluded_destination_names: list[str] | None = None

    def recommend(
        self,
        party_id: str,
        users: list[User],
        **kwargs,
    ) -> list[Destination]:
        self.received_excluded_destination_names = kwargs["excluded_destination_names"]
        return [
            Destination(
                rank=1,
                name="渋谷カフェ",
                latitude=35.0,
                longitude=139.0,
                url="https://example.com",
                opening_hours=None,
                rating=None,
                rating_count=None,
                review=None,
                place_id="google-place-id-1",
                image_url="https://lh3.googleusercontent.com/photo-1",
            )
        ]


class FakeContext:
    def abort(self, code, details):
        raise AssertionError(f"unexpected abort: {code} {details}")


class TestDestinationRecommenderServicer:
    def test_get_destination_recommendation_passes_excluded_destination_names(self) -> None:
        """[正常系] 除外名を usecase へ渡す"""
        service = FakeDestinationRecommendService()
        use_case = RecommendDestinationUseCase(FakeUserRepository(), service)
        servicer = DestinationRecommenderServicer(use_case)

        response = servicer.GetDestinationRecommendation(
            destination_recommender_pb2.GetDestinationRecommendationRequest(
                party_id="party-1",
                blacklist=[
                    destination_recommender_pb2.PlaceID(value=" 渋谷ラーメン "),
                    destination_recommender_pb2.PlaceID(value=""),
                    destination_recommender_pb2.PlaceID(value="渋谷寿司"),
                ],
            ),
            FakeContext(),
        )

        assert service.received_excluded_destination_names == ["渋谷ラーメン", "渋谷寿司"]
        assert [destination.name for destination in response.destinations] == ["渋谷カフェ"]
        assert [destination.id.value for destination in response.destinations] == ["google-place-id-1"]
        assert [destination.image_url for destination in response.destinations] == [
            "https://lh3.googleusercontent.com/photo-1"
        ]
