import os
from typing import Any
from urllib.parse import quote_plus

import boto3
from botocore.client import BaseClient
from botocore.exceptions import BotoCoreError
from botocore.exceptions import ClientError
from dotenv import load_dotenv

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.service import ISearchNearbyDestinationService
from destination_recommender.infra.logger import get_logger

load_dotenv()

# Environment variables used in this file.
AWS_LOCATION_REGION = os.getenv("AWS_LOCATION_REGION")
AWS_REGION = os.getenv("AWS_REGION")
SEARCH_MAX_RESULTS = int(os.getenv("SEARCH_MAX_RESULTS", "20"))
SEARCH_INTENDED_USE = os.getenv("SEARCH_INTENDED_USE", "SingleUse")

LOGGER = get_logger(__name__)

AMAZON_INCLUDE_FOOD_TYPES: list[str] = [
    "american",
    "american-barbecue/southern",
    "american-cajun",
    "american-californian",
    "american-creole",
    "american-native_american",
    "american-soul_food",
    "american-southern",
    "american-southwestern",
    "argentinean",
    "armenian",
    "asian",
    "australian",
    "austrian",
    "azerbaijani",
    "balkan",
    "baltic",
    "belgian",
    "belorusian",
    "bistro",
    "bohemian",
    "brazilian",
    "brazilian-baiana",
    "brazilian-bakery",
    "brazilian-capixaba",
    "brazilian-mineira",
    "breakfast",
    "brewpub",
    "british_isles",
    "brunch",
    "bruneian",
    "burgers",
    "burmese",
    "cambodian",
    "canadian",
    "caribbean",
    "caucasian",
    "chicken",
    "chilean",
    "chinese",
    "chinese-beijing",
    "chinese-cantonese",
    "chinese-guangxi",
    "chinese-hot_pot",
    "chinese-hunan/hubei",
    "chinese-inner_mongolian",
    "chinese-islamic",
    "chinese-jiangsu/zhejiang",
    "chinese-jiangxi",
    "chinese-northeastern",
    "chinese-northwestern",
    "chinese-porridge",
    "chinese-shandong",
    "chinese-shanghai",
    "chinese-szechuan",
    "chinese-taiwanese",
    "chinese-yunnan/guizhou",
    "continental",
    "creperie",
    "cuban",
    "danish",
    "dinner",
    "dutch",
    "east_european",
    "egyptian",
    "ethiopian",
    "european",
    "fast_food",
    "filipino",
    "finnish",
    "fondue",
    "french",
    "french-alsatian",
    "french-auvergnate",
    "french-basque",
    "french-corse",
    "french-lyonnaise",
    "french-provencale",
    "french-sud-ouest",
    "fusion",
    "german",
    "greek",
    "grill",
    "halal",
    "hawaiian/polynesian",
    "hot_dogs",
    "hungarian",
    "ice_cream",
    "indian",
    "indian-bengali",
    "indian-goan",
    "indian-gujarati",
    "indian-hyderabadi",
    "indian-jain",
    "indian-konkani",
    "indian-maharashtrian",
    "indian-malvani",
    "indian-mughlai",
    "indian-north_indian",
    "indian-parsi",
    "indian-punjabi",
    "indian-rajasthani",
    "indian-south_indian",
    "indian-tandoori",
    "indonesian",
    "international",
    "irish",
    "italian",
    "japanese",
    "japanese-chanko",
    "japanese-curry",
    "japanese-fish/other_seafood",
    "japanese-gyoza",
    "japanese-hibachi",
    "japanese-izakaya",
    "japanese-jingisukan",
    "japanese-kaiseki",
    "japanese-okonomiyaki",
    "japanese-ramen",
    "japanese-rice_bowl",
    "japanese-shabushabu",
    "japanese-sukiyaki",
    "japanese-sushi",
    "japanese-sushi_train",
    "japanese-takoyaki",
    "japanese-tempura/other_fried_food",
    "japanese-tonkatsu",
    "japanese-udon/other_noodles",
    "japanese-unagi/anago",
    "japanese-yakiniku",
    "japanese-yakitori/chicken",
    "jewish/kosher",
    "kebab",
    "korean",
    "latin_american",
    "lebanese",
    "lunch",
    "malaysian",
    "maltese",
    "mediterranean",
    "mexican",
    "mexican-oaxaquena",
    "mexican-poblana",
    "mexican-veracruzana",
    "mexican-yucateca",
    "middle_eastern",
    "moroccan",
    "natural/healthy",
    "noodles",
    "north_african",
    "norwegian",
    "oceanic",
    "organic",
    "pakistani",
    "pastries",
    "peruvian",
    "pizza",
    "polish",
    "portuguese",
    "romanian",
    "russian",
    "sandwich",
    "scandinavian",
    "seafood",
    "seychellois",
    "sicilian",
    "singaporean",
    "snacks_and_beverages",
    "soup",
    "south_african",
    "south_american",
    "southeast_asian",
    "spanish",
    "spanish-tapas",
    "sri_lankan",
    "steak_house",
    "surinamese",
    "swedish",
    "swiss",
    "thai",
    "tibetan",
    "turkish",
    "ukrainian",
    "vegan",
    "vegetarian",
    "venezuelan",
    "vietnamese",
    "yemeni",
]

DUMMY_DESTINATIONS: list[Destination] = [
    Destination(
        rank=1,
        name="Destination 1",
        latitude=35.6895,
        longitude=139.6917,
        url="https://example.com/destination/1",
    ),
    Destination(
        rank=2,
        name="Destination 2",
        latitude=35.6895,
        longitude=139.6917,
        url="https://example.com/destination/2",
    ),
    Destination(
        rank=3,
        name="Destination 3",
        latitude=35.6895,
        longitude=139.6917,
        url="https://example.com/destination/3",
    ),
]


class DummySearchNearbyDestinationService(ISearchNearbyDestinationService):
    def search_nearby(self, latitude: float, longitude: float, radius: float, **kwargs) -> list[Destination]:
        LOGGER.debug(
            "dummy nearby search called latitude=%.4f longitude=%.4f radius=%.1f result_count=%d",
            latitude,
            longitude,
            radius,
            len(DUMMY_DESTINATIONS),
        )
        return DUMMY_DESTINATIONS


class AmazonSearchNearbyDestinationService(ISearchNearbyDestinationService):
    """Amazon Location ServiceのSearchNearbyを利用して近傍の目的地を検索するサービス"""

    def __init__(
        self,
        *,
        client: BaseClient | None = None,
        region_name: str | None = None,
        max_results: int | None = None,
        intended_use: str | None = None,
    ) -> None:
        resolved_region = region_name or AWS_LOCATION_REGION or AWS_REGION
        self._client = client or boto3.client("geo-places", region_name=resolved_region)
        self._max_results = max_results if max_results is not None else SEARCH_MAX_RESULTS
        self._intended_use = intended_use or SEARCH_INTENDED_USE
        LOGGER.info(
            "configured amazon nearby search service region=%s max_results=%d intended_use=%s",
            resolved_region,
            self._max_results,
            self._intended_use,
        )

    def search_nearby(self, latitude: float, longitude: float, radius: float, **kwargs) -> list[Destination]:
        request: dict[str, Any] = {
            "QueryPosition": [longitude, latitude],
            "QueryRadius": int(radius),
            "MaxResults": self._max_results,
            "Filter": {
                "IncludeCategories": kwargs.get("include_categories") or ["restaurant"],
            },
            "IntendedUse": self._intended_use,
        }
        include_food_types = self._filter_include_food_types(kwargs.get("include_food_types") or [])
        if include_food_types:
            request["Filter"]["IncludeFoodTypes"] = list(include_food_types)

        LOGGER.info(
            "calling amazon nearby search latitude=%.4f longitude=%.4f radius=%.1f include_food_types=%s",
            latitude,
            longitude,
            radius,
            include_food_types or [],
        )

        try:
            response = self._client.search_nearby(**request)
        except (BotoCoreError, ClientError) as exc:
            if include_food_types:
                LOGGER.warning(
                    "retrying amazon nearby search without include_food_types due to error include_food_types=%s error=%s",
                    include_food_types,
                    exc,
                )
                return self._search_nearby_without_food_types(request)
            LOGGER.exception("amazon nearby search failed")
            raise RuntimeError("failed to search nearby destinations") from exc

        destinations = self._normalize_result_items(response.get("ResultItems", []))
        if not destinations and include_food_types:
            LOGGER.warning(
                "retrying amazon nearby search without include_food_types due to empty result include_food_types=%s",
                include_food_types,
            )
            return self._search_nearby_without_food_types(request)
        LOGGER.info("amazon nearby search completed result_count=%d", len(destinations))
        return destinations

    def _search_nearby_without_food_types(self, request: dict[str, Any]) -> list[Destination]:
        fallback_request = {
            **request,
            "Filter": {
                **request["Filter"],
            },
        }
        fallback_request["Filter"].pop("IncludeFoodTypes", None)

        LOGGER.info("calling amazon nearby search fallback without include_food_types")

        try:
            response = self._client.search_nearby(**fallback_request)
        except (BotoCoreError, ClientError) as exc:
            LOGGER.exception("amazon nearby search fallback failed")
            raise RuntimeError("failed to search nearby destinations") from exc

        destinations = self._normalize_result_items(response.get("ResultItems", []))
        LOGGER.info("amazon nearby search fallback completed result_count=%d", len(destinations))
        return destinations

    def _filter_include_food_types(self, include_food_types: list[str]) -> list[str]:
        normalized_food_types: list[str] = []
        invalid_food_types: list[str] = []

        for food_type in include_food_types:
            normalized_food_type = food_type.strip().lower()
            if normalized_food_type in AMAZON_INCLUDE_FOOD_TYPES and normalized_food_type not in normalized_food_types:
                normalized_food_types.append(normalized_food_type)
                continue
            invalid_food_types.append(food_type)

        if invalid_food_types:
            LOGGER.warning(
                "dropping unsupported amazon food types requested=%s supported_count=%d",
                invalid_food_types,
                len(AMAZON_INCLUDE_FOOD_TYPES),
            )

        return normalized_food_types

    def _normalize_result_items(self, result_items: list[dict[str, Any]]) -> list[Destination]:
        destinations: list[Destination] = []
        for result_item in result_items:
            coordinates = self._extract_coordinates(result_item)
            title = result_item.get("Title")
            if title is None or coordinates is None:
                continue

            longitude, latitude = coordinates
            destinations.append(
                Destination(
                    rank=len(destinations) + 1,
                    name=title,
                    latitude=latitude,
                    longitude=longitude,
                    url=self._build_fallback_url(title, latitude, longitude),
                )
            )
        return destinations

    def _extract_coordinates(self, result_item: dict[str, Any]) -> tuple[float, float] | None:
        access_points = result_item.get("AccessPoints") or []
        if access_points:
            position = access_points[0].get("Position")
            if self._is_position(position):
                return float(position[0]), float(position[1])

        position = result_item.get("Position")
        if self._is_position(position):
            return float(position[0]), float(position[1])

        return None

    def _is_position(self, value: Any) -> bool:
        return isinstance(value, list) and len(value) >= 2

    def _build_fallback_url(self, title: str, latitude: float, longitude: float) -> str:
        query = quote_plus(f"{title} {latitude},{longitude}")
        return f"https://www.google.com/maps/search/?api=1&query={query}"
