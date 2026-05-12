from __future__ import annotations

from datetime import date
from datetime import datetime
from datetime import timedelta
from datetime import timezone
from typing import Any
from urllib.parse import quote_plus

import requests

from destination_recommender.domain.entities import DayOfWeek
from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import OpeningHours
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class GooglePlacesNearbyDestination:
    """Google Places API Nearby Searchを利用して近傍の目的地を検索する"""

    _DEFAULT_PROVIDER = "google"
    FILTER_NAME = "Google Places API Nearby Search includedPrimaryTypes"
    _DEFAULT_API_ENDPOINT: str = "https://places.googleapis.com/v1/places:searchNearby"
    _DEFAULT_MAX_RESULT_COUNT: int = 20
    _DEFAULT_LANGUAGE_CODE: str = "ja"
    _DEFAULT_RANK_PREFERENCE: str = "DISTANCE"
    _DEFAULT_PHOTO_MAX_WIDTH_PX: int = 800
    _DEFAULT_FIELD_MASK: str = (
        "places.id,places.displayName,places.location,places.googleMapsUri,places.primaryType,"
        "places.rating,places.userRatingCount,places.priceLevel,places.reviewSummary,"
        "places.utcOffsetMinutes,places.currentOpeningHours,places.regularOpeningHours,places.photos"
    )
    _PRICE_LEVEL_BY_NAME = {
        "PRICE_LEVEL_FREE": 0,
        "PRICE_LEVEL_INEXPENSIVE": 1,
        "PRICE_LEVEL_MODERATE": 2,
        "PRICE_LEVEL_EXPENSIVE": 3,
        "PRICE_LEVEL_VERY_EXPENSIVE": 4,
    }
    SUPPORTED_FOOD_TYPES: list[str] = [
        "acai_shop",
        "afghani_restaurant",
        "african_restaurant",
        "american_restaurant",
        "argentinian_restaurant",
        "asian_fusion_restaurant",
        "asian_restaurant",
        "australian_restaurant",
        "austrian_restaurant",
        "bagel_shop",
        "bakery",
        "bangladeshi_restaurant",
        "bar",
        "bar_and_grill",
        "barbecue_restaurant",
        "basque_restaurant",
        "bavarian_restaurant",
        "beer_garden",
        "belgian_restaurant",
        "bistro",
        "brazilian_restaurant",
        "breakfast_restaurant",
        "brewery",
        "brewpub",
        "british_restaurant",
        "brunch_restaurant",
        "buffet_restaurant",
        "burmese_restaurant",
        "burrito_restaurant",
        "cafe",
        "cafeteria",
        "cajun_restaurant",
        "cake_shop",
        "californian_restaurant",
        "cambodian_restaurant",
        "candy_store",
        "cantonese_restaurant",
        "caribbean_restaurant",
        "cat_cafe",
        "chicken_restaurant",
        "chicken_wings_restaurant",
        "chilean_restaurant",
        "chinese_noodle_restaurant",
        "chinese_restaurant",
        "chocolate_factory",
        "chocolate_shop",
        "cocktail_bar",
        "coffee_roastery",
        "coffee_shop",
        "coffee_stand",
        "colombian_restaurant",
        "confectionery",
        "croatian_restaurant",
        "cuban_restaurant",
        "czech_restaurant",
        "danish_restaurant",
        "deli",
        "dessert_restaurant",
        "dessert_shop",
        "dim_sum_restaurant",
        "diner",
        "dog_cafe",
        "donut_shop",
        "dumpling_restaurant",
        "dutch_restaurant",
        "eastern_european_restaurant",
        "ethiopian_restaurant",
        "european_restaurant",
        "falafel_restaurant",
        "family_restaurant",
        "fast_food_restaurant",
        "filipino_restaurant",
        "fine_dining_restaurant",
        "fish_and_chips_restaurant",
        "fondue_restaurant",
        "food_court",
        "french_restaurant",
        "fusion_restaurant",
        "gastropub",
        "german_restaurant",
        "greek_restaurant",
        "gyro_restaurant",
        "halal_restaurant",
        "hamburger_restaurant",
        "hawaiian_restaurant",
        "hookah_bar",
        "hot_dog_restaurant",
        "hot_dog_stand",
        "hot_pot_restaurant",
        "hungarian_restaurant",
        "ice_cream_shop",
        "indian_restaurant",
        "indonesian_restaurant",
        "irish_pub",
        "irish_restaurant",
        "israeli_restaurant",
        "italian_restaurant",
        "japanese_curry_restaurant",
        "japanese_izakaya_restaurant",
        "japanese_restaurant",
        "juice_shop",
        "kebab_shop",
        "korean_barbecue_restaurant",
        "korean_restaurant",
        "latin_american_restaurant",
        "lebanese_restaurant",
        "lounge_bar",
        "malaysian_restaurant",
        "meal_delivery",
        "meal_takeaway",
        "mediterranean_restaurant",
        "mexican_restaurant",
        "middle_eastern_restaurant",
        "mongolian_barbecue_restaurant",
        "moroccan_restaurant",
        "noodle_shop",
        "north_indian_restaurant",
        "oyster_bar_restaurant",
        "pakistani_restaurant",
        "pastry_shop",
        "persian_restaurant",
        "peruvian_restaurant",
        "pizza_delivery",
        "pizza_restaurant",
        "polish_restaurant",
        "portuguese_restaurant",
        "pub",
        "ramen_restaurant",
        "restaurant",
        "romanian_restaurant",
        "russian_restaurant",
        "salad_shop",
        "sandwich_shop",
        "scandinavian_restaurant",
        "seafood_restaurant",
        "shawarma_restaurant",
        "snack_bar",
        "soul_food_restaurant",
        "soup_restaurant",
        "south_american_restaurant",
        "south_indian_restaurant",
        "southwestern_us_restaurant",
        "spanish_restaurant",
        "sports_bar",
        "sri_lankan_restaurant",
        "steak_house",
        "sushi_restaurant",
        "swiss_restaurant",
        "taco_restaurant",
        "taiwanese_restaurant",
        "tapas_restaurant",
        "tea_house",
        "tex_mex_restaurant",
        "thai_restaurant",
        "tibetan_restaurant",
        "tonkatsu_restaurant",
        "turkish_restaurant",
        "ukrainian_restaurant",
        "vegan_restaurant",
        "vegetarian_restaurant",
        "vietnamese_restaurant",
        "western_restaurant",
        "wine_bar",
        "winery",
        "yakiniku_restaurant",
        "yakitori_restaurant",
    ]

    def __init__(
        self,
        *,
        api_key: str | None = None,
        api_endpoint: str | None = None,
        max_result_count: int | None = None,
        language_code: str | None = None,
        rank_preference: str | None = None,
        field_mask: str | None = None,
        photo_max_width_px: int | None = None,
    ) -> None:
        """Google Places Nearby Search の利用設定を初期化する"""
        if not api_key:
            raise ValueError("GOOGLE_MAPS_API_KEY is required for SEARCH_NEARBY_PROVIDER=google")
        if photo_max_width_px is not None and photo_max_width_px <= 0:
            raise ValueError("photo_max_width_px must be greater than 0")

        self._api_key = api_key
        self._api_endpoint = api_endpoint or self._DEFAULT_API_ENDPOINT
        self._max_result_count = max_result_count if max_result_count is not None else self._DEFAULT_MAX_RESULT_COUNT
        self._language_code = language_code or self._DEFAULT_LANGUAGE_CODE
        self._rank_preference = rank_preference or self._DEFAULT_RANK_PREFERENCE
        self._field_mask = field_mask or self._DEFAULT_FIELD_MASK
        self._photo_max_width_px = photo_max_width_px or self._DEFAULT_PHOTO_MAX_WIDTH_PX

    def _build_request(
        self,
        *,
        latitude: float,
        longitude: float,
        radius: float,
        include_food_types: list[str],
    ) -> dict[str, Any]:
        """Nearby Search 用のリクエストボディを組み立てる"""
        return {
            "maxResultCount": self._max_result_count,
            "locationRestriction": {
                "circle": {
                    "center": {
                        "latitude": latitude,
                        "longitude": longitude,
                    },
                    "radius": radius,
                }
            },
            "rankPreference": self._rank_preference,
            "languageCode": self._language_code,
            "includedPrimaryTypes": include_food_types,
        }

    def _build_headers(self) -> dict[str, str]:
        """Google Places API 呼び出し用のヘッダーを構築する"""
        return {
            "Content-Type": "application/json",
            "X-Goog-Api-Key": self._api_key,
            "X-Goog-FieldMask": self._field_mask,
        }

    def _build_fallback_url(self, title: str, latitude: float, longitude: float) -> str:
        """Google Maps 検索のフォールバック URL を生成する"""
        query = quote_plus(f"{title} {latitude},{longitude}")
        return f"https://www.google.com/maps/search/?api=1&query={query}"

    def _build_photo_media_url(self, photo_name: str) -> str:
        """Google Places Photo Media API の URL を生成する"""
        return f"https://places.googleapis.com/v1/{photo_name}/media"

    def _extract_photo_name(self, place: dict[str, Any]) -> str | None:
        """Google Places のレスポンスから最初の photo resource name を取り出す"""
        photos = place.get("photos")
        if not isinstance(photos, list):
            return None
        for photo in photos:
            if not isinstance(photo, dict):
                continue
            photo_name = photo.get("name")
            if isinstance(photo_name, str) and photo_name:
                return photo_name
        return None

    def resolve_photo_url(self, photo_name: str) -> str:
        """Place Photo の media endpoint から画像 URL を取得する"""
        try:
            response = requests.get(
                self._build_photo_media_url(photo_name),
                params={
                    "maxWidthPx": self._photo_max_width_px,
                    "skipHttpRedirect": "true",
                    "key": self._api_key,
                },
            )
            response.raise_for_status()
            photo_uri = response.json().get("photoUri")
        except (ValueError, requests.RequestException) as exc:
            logger.warning("failed to fetch Google Places photo uri: photo_name=%s error=%s", photo_name, exc)
            return ""
        return photo_uri if isinstance(photo_uri, str) else ""

    def _build_place_timezone(self, place: dict[str, Any]) -> timezone | None:
        """Google Places のレスポンスからタイムゾーンを解決する"""
        utc_offset_minutes = place.get("utcOffsetMinutes")
        if not isinstance(utc_offset_minutes, int | float):
            return None
        return timezone(timedelta(minutes=int(utc_offset_minutes)))

    def _build_local_datetime(
        self,
        point: dict[str, Any] | None,
        place_timezone: timezone,
        reference_local_datetime: datetime,
    ) -> datetime | None:
        """Google Places の営業時間ポイントをローカル日時へ変換する"""
        if not point:
            return None
        hour = point.get("hour")
        minute = point.get("minute", 0)
        if not isinstance(hour, int) or not isinstance(minute, int):
            return None

        point_date = point.get("date")
        if isinstance(point_date, dict):
            year = point_date.get("year")
            month = point_date.get("month")
            day = point_date.get("day")
            if all(isinstance(value, int) for value in (year, month, day)):
                return datetime(year, month, day, hour, minute, tzinfo=place_timezone)

        google_day = point.get("day")
        if not isinstance(google_day, int):
            return None
        current_google_day = (reference_local_datetime.weekday() + 1) % 7
        start_of_week = reference_local_datetime.date() - timedelta(days=current_google_day)
        resolved_date = start_of_week + timedelta(days=google_day)
        return datetime(resolved_date.year, resolved_date.month, resolved_date.day, hour, minute, tzinfo=place_timezone)

    def _current_opening_hours_applicable(
        self,
        current_opening_hours: dict[str, Any] | None,
        desired_start_local: datetime,
        desired_end_local: datetime,
    ) -> bool:
        """currentOpeningHours が指定日の判定に使えるか確認する"""
        if not current_opening_hours:
            return False
        periods = current_opening_hours.get("periods")
        if not isinstance(periods, list) or not periods:
            return False

        dates: list[date] = []
        for period in periods:
            if not isinstance(period, dict):
                continue
            for point_name in ("open", "close"):
                point = period.get(point_name)
                if not isinstance(point, dict):
                    continue
                point_date = point.get("date")
                if not isinstance(point_date, dict):
                    continue
                year = point_date.get("year")
                month = point_date.get("month")
                day = point_date.get("day")
                if all(isinstance(value, int) for value in (year, month, day)):
                    dates.append(date(year, month, day))

        if not dates:
            return False

        start_date = min(dates)
        end_date = max(dates)
        return (
            start_date <= desired_start_local.date() <= end_date or start_date <= desired_end_local.date() <= end_date
        )

    def _build_opening_hours(
        self,
        place: dict[str, Any],
        *,
        start_at: datetime | None,
        end_at: datetime | None,
    ) -> list[OpeningHours] | None:
        """Google Places の営業時間をドメインの OpeningHours 一覧へ変換する"""
        place_timezone = self._build_place_timezone(place)
        if place_timezone is None:
            return None

        current_opening_hours = place.get("currentOpeningHours")
        regular_opening_hours = place.get("regularOpeningHours")
        reference_local_datetime = (
            start_at.astimezone(place_timezone) if start_at is not None else datetime.now(place_timezone)
        )
        opening_hours_source = current_opening_hours or regular_opening_hours
        if start_at is not None and end_at is not None:
            desired_start_local = start_at.astimezone(place_timezone)
            desired_end_local = end_at.astimezone(place_timezone)
            if not self._current_opening_hours_applicable(
                current_opening_hours,
                desired_start_local,
                desired_end_local,
            ):
                opening_hours_source = regular_opening_hours

        if not isinstance(opening_hours_source, dict):
            return None
        periods = opening_hours_source.get("periods")
        if not isinstance(periods, list):
            return None

        resolved_opening_hours: list[OpeningHours] = []
        for period in periods:
            if not isinstance(period, dict):
                continue
            open_at = self._build_local_datetime(period.get("open"), place_timezone, reference_local_datetime)
            if open_at is None:
                continue
            close_at = self._build_local_datetime(period.get("close"), place_timezone, reference_local_datetime)
            if close_at is None:
                close_at = open_at + timedelta(days=1)
            resolved_opening_hours.append(
                OpeningHours(
                    day=DayOfWeek(open_at.weekday()),
                    open=open_at,
                    close=close_at,
                )
            )

        return resolved_opening_hours or None

    def _build_price_level(self, place: dict[str, Any]) -> int | None:
        """Google Places の価格帯を内部表現へ変換する"""
        price_level = place.get("priceLevel")
        if not isinstance(price_level, str):
            return None
        return self._PRICE_LEVEL_BY_NAME.get(price_level)

    def _destination_opening_hours_contains_window(
        self,
        destination: Destination,
        start_at: datetime,
        end_at: datetime,
    ) -> bool:
        """目的地の営業時間が指定された時間帯を完全に含むか判定する"""
        opening_hours = destination.opening_hours
        if not opening_hours:
            return False

        for opening_hour in opening_hours:
            desired_start_local = start_at.astimezone(opening_hour.open.tzinfo)
            desired_end_local = end_at.astimezone(opening_hour.close.tzinfo)
            if opening_hour.open <= desired_start_local and desired_end_local <= opening_hour.close:
                return True
        return False

    def _matches_price_level(self, place: dict[str, Any], max_price_level: int | None) -> bool:
        """指定された価格帯上限に収まる候補か判定する"""
        if max_price_level is None:
            return True
        price_level = self._build_price_level(place)
        return price_level is not None and price_level <= max_price_level

    def _requests_to_destinations(
        self,
        places: list[dict[str, Any]],
        *,
        start_at: datetime | None,
        end_at: datetime | None,
        max_price_level: int | None,
    ) -> list[Destination]:
        """Google Places のレスポンスをドメインの目的地一覧へ変換する"""
        destinations: list[Destination] = []
        for place in places:
            if not self._matches_price_level(place, max_price_level):
                continue
            display_name = place.get("displayName") or {}
            location = place.get("location") or {}
            name = display_name.get("text")
            latitude = location.get("latitude")
            longitude = location.get("longitude")
            if name is None or latitude is None or longitude is None:
                continue

            resolved_latitude = float(latitude)
            resolved_longitude = float(longitude)
            rating = place.get("rating")
            rating_count = place.get("userRatingCount")
            photo_name = self._extract_photo_name(place)
            destination = Destination(
                rank=len(destinations) + 1,
                name=name,
                latitude=resolved_latitude,
                longitude=resolved_longitude,
                url=place.get("googleMapsUri") or self._build_fallback_url(name, resolved_latitude, resolved_longitude),
                opening_hours=self._build_opening_hours(
                    place,
                    start_at=start_at,
                    end_at=end_at,
                ),
                rating=float(rating) if isinstance(rating, int | float) else None,
                rating_count=int(rating_count) if isinstance(rating_count, int | float) else None,
                review=((place.get("reviewSummary") or {}).get("text") or {}).get("text"),
                place_id=str(place.get("id") or ""),
                photo_name=photo_name or "",
            )
            if start_at is not None and end_at is not None:
                if not self._destination_opening_hours_contains_window(destination, start_at, end_at):
                    continue
            destinations.append(destination)
        return destinations

    def search_nearby(
        self,
        center_latitude: float,
        center_longitude: float,
        radius_meters: float,
        include_food_types: list[str] | None = None,
        start_at: datetime | None = None,
        end_at: datetime | None = None,
        max_price_level: int | None = None,
        **kwargs,
    ) -> list[Destination]:
        """指定条件で近傍の目的地を検索する"""
        request = self._build_request(
            latitude=center_latitude,
            longitude=center_longitude,
            radius=radius_meters,
            include_food_types=include_food_types or [],
        )

        response = requests.post(
            self._api_endpoint,
            json=request,
            headers=self._build_headers(),
        )
        response.raise_for_status()
        places = response.json().get("places", [])
        logger.info(f"GooglePlacesNearbyDestination.search_nearby completed: len(places)={len(places)}")
        return self._requests_to_destinations(
            places,
            start_at=start_at,
            end_at=end_at,
            max_price_level=max_price_level,
        )
