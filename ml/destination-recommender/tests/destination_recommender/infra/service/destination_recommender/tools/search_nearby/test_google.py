from datetime import UTC
from datetime import datetime
from typing import Any

import pytest

from destination_recommender.domain.entities import DayOfWeek
from destination_recommender.infra.service.destination_recommender.tools.search_nearby.google import (
    GooglePlacesNearbyDestination,
)


class FakeResponse:
    def __init__(self, body: dict[str, Any]) -> None:
        self._body = body

    def raise_for_status(self) -> None:
        return None

    def json(self) -> dict[str, Any]:
        return self._body


def _place(name: str, price_level: str = "PRICE_LEVEL_MODERATE", **overrides: Any) -> dict[str, Any]:
    place = {
        "id": f"place-id-{name}",
        "displayName": {"text": name},
        "googleMapsUri": f"https://maps.example.com/{name}",
        "location": {"latitude": 35.0, "longitude": 139.0},
        "priceLevel": price_level,
        "rating": 4.2,
        "reviewSummary": {"text": {"text": "落ち着いた店です"}},
        "userRatingCount": 120,
    }
    place.update(overrides)
    return place


def _weekly_opening_hours(
    *,
    open_day: int = 3,
    open_hour: int = 11,
    close_day: int = 3,
    close_hour: int = 15,
) -> dict[str, Any]:
    return {
        "periods": [
            {
                "open": {"day": open_day, "hour": open_hour, "minute": 0},
                "close": {"day": close_day, "hour": close_hour, "minute": 0},
            }
        ]
    }


def _dated_opening_hours(
    *,
    year: int = 2026,
    month: int = 4,
    day: int = 29,
    open_hour: int = 11,
    close_hour: int = 15,
) -> dict[str, Any]:
    point_date = {"year": year, "month": month, "day": day}
    return {
        "periods": [
            {
                "open": {"date": point_date, "hour": open_hour, "minute": 0},
                "close": {"date": point_date, "hour": close_hour, "minute": 0},
            }
        ]
    }


class TestGooglePlacesNearbyDestination:
    def test_init_requires_api_key(self) -> None:
        """[異常系] API keyが設定されていない場合はエラーにする"""
        with pytest.raises(ValueError, match="GOOGLE_MAPS_API_KEY is required"):
            GooglePlacesNearbyDestination(api_key=None)

    def test_search_nearby_sends_request_and_maps_places(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[正常系] Places APIから取得した情報を目的地へ変換する"""
        received_request: dict[str, Any] = {}

        def fake_post(url: str, json: dict[str, Any], headers: dict[str, str]) -> FakeResponse:
            received_request["url"] = url
            received_request["json"] = json
            received_request["headers"] = headers
            return FakeResponse({"places": [_place("渋谷カフェ")]})

        monkeypatch.setattr("requests.post", fake_post)
        tool = GooglePlacesNearbyDestination(
            api_key="api-key",
            api_endpoint="https://places.example.com/search",
            max_result_count=3,
        )

        destinations = tool.search_nearby(
            center_latitude=35.0,
            center_longitude=139.0,
            radius_meters=800,
            include_food_types=["cafe"],
            max_price_level=2,
        )

        assert received_request["url"] == "https://places.example.com/search"
        assert received_request["json"]["includedPrimaryTypes"] == ["cafe"]
        assert received_request["json"]["maxResultCount"] == 3
        assert received_request["headers"]["X-Goog-Api-Key"] == "api-key"
        assert "places.id" in received_request["headers"]["X-Goog-FieldMask"]
        assert "places.photos" in received_request["headers"]["X-Goog-FieldMask"]
        assert [(destination.rank, destination.name) for destination in destinations] == [
            (1, "渋谷カフェ"),
        ]
        assert destinations[0].place_id == "place-id-渋谷カフェ"
        assert destinations[0].rating == 4.2
        assert destinations[0].rating_count == 120
        assert destinations[0].review == "落ち着いた店です"

    def test_search_nearby_maps_photo_name(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[正常系] Places APIから取得したphoto resource nameを保持する"""
        def fake_post(url: str, json: dict[str, Any], headers: dict[str, str]) -> FakeResponse:
            return FakeResponse(
                {
                    "places": [
                        _place(
                            "渋谷カフェ",
                            photos=[{"name": "places/place-id-1/photos/photo-1"}],
                        )
                    ]
                }
            )

        def fake_get(url: str, params: dict[str, Any]) -> FakeResponse:
            raise AssertionError("photo URL should be resolved after ranking")

        monkeypatch.setattr("requests.post", fake_post)
        monkeypatch.setattr("requests.get", fake_get)
        tool = GooglePlacesNearbyDestination(api_key="api-key")

        destinations = tool.search_nearby(
            center_latitude=35.0,
            center_longitude=139.0,
            radius_meters=800,
            include_food_types=["cafe"],
            max_price_level=2,
        )

        assert destinations[0].photo_name == "places/place-id-1/photos/photo-1"
        assert destinations[0].image_url == ""

    def test_resolve_photo_url_fetches_photo_uri(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[正常系] Google Place Photoから画像URLを取得する"""
        received_photo_request: dict[str, Any] = {}

        def fake_get(url: str, params: dict[str, Any]) -> FakeResponse:
            received_photo_request["url"] = url
            received_photo_request["params"] = params
            return FakeResponse({"photoUri": "https://lh3.googleusercontent.com/photo-1"})

        monkeypatch.setattr("requests.get", fake_get)
        tool = GooglePlacesNearbyDestination(api_key="api-key", photo_max_width_px=640)

        image_url = tool.resolve_photo_url("places/place-id-1/photos/photo-1")

        assert received_photo_request["url"] == "https://places.googleapis.com/v1/places/place-id-1/photos/photo-1/media"
        assert received_photo_request["params"] == {
            "maxWidthPx": 640,
            "skipHttpRedirect": "true",
            "key": "api-key",
        }
        assert image_url == "https://lh3.googleusercontent.com/photo-1"

    def test_search_nearby_filters_by_price_level(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[正常系] 価格上限で絞り込む"""

        def fake_post(url: str, json: dict[str, Any], headers: dict[str, str]) -> FakeResponse:
            return FakeResponse(
                {
                    "places": [
                        _place("安い店", "PRICE_LEVEL_INEXPENSIVE"),
                        _place("高い店", "PRICE_LEVEL_EXPENSIVE"),
                    ]
                }
            )

        monkeypatch.setattr("requests.post", fake_post)
        tool = GooglePlacesNearbyDestination(api_key="api-key")

        destinations = tool.search_nearby(
            center_latitude=35.0,
            center_longitude=139.0,
            radius_meters=800,
            include_food_types=["restaurant"],
            max_price_level=2,
        )

        assert [destination.name for destination in destinations] == ["安い店"]

    def test_search_nearby_filters_by_opening_hours(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[正常系] 指定時間帯を営業時間に含む目的地だけを返す"""
        start_at = datetime(2026, 4, 29, 3, 0, tzinfo=UTC)
        end_at = datetime(2026, 4, 29, 4, 0, tzinfo=UTC)

        def fake_post(url: str, json: dict[str, Any], headers: dict[str, str]) -> FakeResponse:
            return FakeResponse(
                {
                    "places": [
                        _place(
                            "ランチ営業の店",
                            utcOffsetMinutes=540,
                            regularOpeningHours=_weekly_opening_hours(open_hour=11, close_hour=15),
                        ),
                        _place(
                            "午前のみの店",
                            utcOffsetMinutes=540,
                            regularOpeningHours=_weekly_opening_hours(open_hour=9, close_hour=11),
                        ),
                        _place("営業時間不明の店"),
                    ]
                }
            )

        monkeypatch.setattr("requests.post", fake_post)
        tool = GooglePlacesNearbyDestination(api_key="api-key")

        destinations = tool.search_nearby(
            center_latitude=35.0,
            center_longitude=139.0,
            radius_meters=800,
            include_food_types=["restaurant"],
            start_at=start_at,
            end_at=end_at,
        )

        assert [destination.name for destination in destinations] == ["ランチ営業の店"]
        assert destinations[0].opening_hours is not None
        opening_hour = destinations[0].opening_hours[0]
        assert opening_hour.day is DayOfWeek.WEDNESDAY
        assert opening_hour.open.isoformat() == "2026-04-29T11:00:00+09:00"
        assert opening_hour.close.isoformat() == "2026-04-29T15:00:00+09:00"

    def test_search_nearby_uses_regular_hours_when_current_hours_are_outside_requested_date(
        self,
        monkeypatch: pytest.MonkeyPatch,
    ) -> None:
        """[正常系] currentOpeningHoursが対象日外なら通常営業時間で判定する"""
        start_at = datetime(2026, 4, 29, 3, 0, tzinfo=UTC)
        end_at = datetime(2026, 4, 29, 4, 0, tzinfo=UTC)

        def fake_post(url: str, json: dict[str, Any], headers: dict[str, str]) -> FakeResponse:
            return FakeResponse(
                {
                    "places": [
                        _place(
                            "通常営業時間で開いている店",
                            utcOffsetMinutes=540,
                            currentOpeningHours=_dated_opening_hours(year=2026, month=4, day=22),
                            regularOpeningHours=_weekly_opening_hours(open_hour=11, close_hour=15),
                        ),
                        _place(
                            "対象日の短縮営業で閉まる店",
                            utcOffsetMinutes=540,
                            currentOpeningHours=_dated_opening_hours(
                                year=2026,
                                month=4,
                                day=29,
                                open_hour=9,
                                close_hour=11,
                            ),
                            regularOpeningHours=_weekly_opening_hours(open_hour=11, close_hour=15),
                        ),
                    ]
                }
            )

        monkeypatch.setattr("requests.post", fake_post)
        tool = GooglePlacesNearbyDestination(api_key="api-key")

        destinations = tool.search_nearby(
            center_latitude=35.0,
            center_longitude=139.0,
            radius_meters=800,
            include_food_types=["restaurant"],
            start_at=start_at,
            end_at=end_at,
        )

        assert [destination.name for destination in destinations] == ["通常営業時間で開いている店"]
        assert destinations[0].opening_hours is not None
        assert destinations[0].opening_hours[0].open.date().isoformat() == "2026-04-29"
