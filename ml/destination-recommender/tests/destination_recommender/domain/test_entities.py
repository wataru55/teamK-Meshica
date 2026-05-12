from datetime import UTC
from datetime import datetime

from destination_recommender.domain.entities import DayOfWeek
from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import OpeningHours
from destination_recommender.domain.entities import Party
from destination_recommender.domain.entities import PriceLevel
from destination_recommender.domain.entities import User


class TestEntities:
    def test_user_and_party_hold_member_data(self) -> None:
        """[正常系] Party は User 一覧を保持する"""
        user = User(id="user-1", bio="カフェが好き", latitude=35.0, longitude=139.0)

        party = Party(id="party-1", users=[user])

        assert party.id == "party-1"
        assert party.users == [user]

    def test_destination_holds_recommendation_data(self) -> None:
        """[正常系] Destination は推薦情報を保持する"""
        opening_hours = [
            OpeningHours(
                day=DayOfWeek.MONDAY,
                open=datetime(2026, 4, 27, 11, 0, tzinfo=UTC),
                close=datetime(2026, 4, 27, 15, 0, tzinfo=UTC),
            )
        ]

        destination = Destination(
            rank=1,
            name="渋谷カフェ",
            latitude=35.0,
            longitude=139.0,
            url="https://example.com",
            opening_hours=opening_hours,
            rating=4.2,
            rating_count=120,
            review="落ち着いた店内",
            place_id="google-place-id-1",
            image_url="https://lh3.googleusercontent.com/photo",
        )

        assert destination.rank == 1
        assert destination.name == "渋谷カフェ"
        assert destination.opening_hours == opening_hours
        assert destination.rating == 4.2
        assert destination.place_id == "google-place-id-1"
        assert destination.image_url == "https://lh3.googleusercontent.com/photo"

    def test_price_level_matches_google_values(self) -> None:
        """[正常系] 価格帯は Google の値に対応する"""
        assert PriceLevel.FREE.value == 0
        assert PriceLevel.INEXPENSIVE.value == 1
        assert PriceLevel.MODERATE.value == 2
        assert PriceLevel.EXPENSIVE.value == 3
        assert PriceLevel.VERY_EXPENSIVE.value == 4
