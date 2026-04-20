import json
from collections.abc import Iterable
from typing import Any

from pydantic import BaseModel
from pydantic import Field
from pydantic import ValidationError
from pydantic import field_validator

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.domain.service import IDestinationRecommendService
from destination_recommender.domain.service import ILLMService
from destination_recommender.domain.service import ISearchNearbyDestinationService
from destination_recommender.infra.logger import get_logger
from destination_recommender.infra.service.search_nearby_destination import AMAZON_INCLUDE_FOOD_TYPES

LOGGER = get_logger(__name__)


class DummyDestinationRecommendService(IDestinationRecommendService):
    def __init__(
        self,
        search_nearby_destination_service: ISearchNearbyDestinationService,
        llm_service: ILLMService,
        radius: float,
    ) -> None:
        self._search_nearby_destination_service = search_nearby_destination_service
        self._llm_service = llm_service
        self._radius = radius

    def recommend(self, users: list[User]) -> list[Destination]:
        center_latitude = sum(user.latitude for user in users) / len(users)
        center_longitude = sum(user.longitude for user in users) / len(users)
        LOGGER.debug(
            "dummy destination recommend called user_count=%d radius=%.1f",
            len(users),
            self._radius,
        )
        destinations = self._search_nearby_destination_service.search_nearby(
            center_latitude,
            center_longitude,
            self._radius,
        )

        prompt = f"Recommend destinations for users: {users}"
        self._llm_service.generate(prompt)

        return destinations


class DestinationPreference(BaseModel):
    include_food_types: list[str] = Field(min_length=3, max_length=3)
    reason: str = ""

    @field_validator("include_food_types")
    @classmethod
    def validate_include_food_types(cls, value: list[str]) -> list[str]:
        invalid_food_types = [food_type for food_type in value if food_type not in AMAZON_INCLUDE_FOOD_TYPES]
        if invalid_food_types:
            raise ValueError(f"unsupported food types: {invalid_food_types}")
        return value


class RankedDestination(BaseModel):
    name: str
    rank: int


class DestinationRanking(BaseModel):
    ranked_destinations: list[RankedDestination] = Field(default_factory=list)
    reason: str = ""


class DestinationRecommenderService(IDestinationRecommendService):
    def __init__(
        self,
        search_nearby_destination_service: ISearchNearbyDestinationService,
        llm_service: ILLMService,
        radius: float,
        llm_retry_attempts: int = 2,
    ) -> None:
        self._search_nearby_destination_service = search_nearby_destination_service
        self._llm_service = llm_service
        self._radius = radius
        self._llm_retry_attempts = llm_retry_attempts

    def recommend(self, users: list[User]) -> list[Destination]:
        center_latitude = sum(user.latitude for user in users) / len(users)
        center_longitude = sum(user.longitude for user in users) / len(users)
        LOGGER.info(
            "starting destination recommendation user_count=%d center=(%.4f, %.4f) radius=%.1f",
            len(users),
            center_latitude,
            center_longitude,
            self._radius,
        )
        preference = self._recommend_preference(users)
        LOGGER.info(
            "inferred destination preference include_food_types=%s reason=%s",
            preference.include_food_types,
            preference.reason,
        )
        destinations = self._search_destinations_by_food_types(
            center_latitude=center_latitude,
            center_longitude=center_longitude,
            include_food_types=preference.include_food_types,
        )
        if not destinations:
            LOGGER.info("no nearby destinations found")
            return []

        ranked_destinations = self._rank_destinations(users, destinations)
        LOGGER.info("destination recommendation completed result_count=%d", len(ranked_destinations))
        return ranked_destinations

    def _recommend_preference(self, users: list[User]) -> DestinationPreference:
        prompt = self._build_preference_prompt(users)
        fallback = DestinationPreference(
            include_food_types=["japanese", "japanese-yakiniku", "steak_house"],
            reason="fallback preference",
        )
        return self._invoke_structured_llm(
            prompt=prompt,
            schema=DestinationPreference,
            fallback=fallback,
            users=users,
        )

    def _search_destinations_by_food_types(
        self,
        *,
        center_latitude: float,
        center_longitude: float,
        include_food_types: list[str],
    ) -> list[Destination]:
        merged_destinations: list[Destination] = []
        seen_destination_keys: set[tuple[str, float, float]] = set()

        for food_type in include_food_types:
            LOGGER.info("searching destinations for food_type=%s", food_type)
            destinations = self._search_nearby_destination_service.search_nearby(
                center_latitude,
                center_longitude,
                self._radius,
                include_food_types=[food_type],
            )
            LOGGER.info("food_type search completed food_type=%s result_count=%d", food_type, len(destinations))

            for destination in destinations:
                destination_key = (destination.name, destination.latitude, destination.longitude)
                if destination_key in seen_destination_keys:
                    continue
                merged_destinations.append(
                    Destination(
                        rank=len(merged_destinations) + 1,
                        name=destination.name,
                        latitude=destination.latitude,
                        longitude=destination.longitude,
                        url=destination.url,
                    )
                )
                seen_destination_keys.add(destination_key)

        LOGGER.info(
            "merged destinations across food type searches include_food_types=%s unique_result_count=%d",
            include_food_types,
            len(merged_destinations),
        )
        return merged_destinations

    def _rank_destinations(self, users: list[User], destinations: list[Destination]) -> list[Destination]:
        prompt = self._build_ranking_prompt(users, destinations)
        fallback = self._fallback_rank(destinations)
        ranking = self._invoke_structured_llm(
            prompt=prompt,
            schema=DestinationRanking,
            fallback=DestinationRanking(
                ranked_destinations=[RankedDestination(name=d.name, rank=d.rank) for d in fallback],
                reason="fallback ranking",
            ),
            users=users,
            candidates=destinations,
        )
        return self._apply_ranking(destinations, ranking)

    def _invoke_structured_llm(
        self,
        *,
        prompt: str,
        schema: type[BaseModel],
        fallback: BaseModel,
        **kwargs,
    ) -> BaseModel:
        for attempt in range(1, self._llm_retry_attempts + 1):
            try:
                response = self._llm_service.generate(prompt, schema=schema, **kwargs)
                return self._coerce_schema(schema, response)
            except (json.JSONDecodeError, TypeError, ValidationError, ValueError) as exc:
                LOGGER.warning(
                    "structured llm response validation failed schema=%s attempt=%d/%d error=%s",
                    schema.__name__,
                    attempt,
                    self._llm_retry_attempts,
                    exc,
                )
                continue
        LOGGER.warning("using fallback structured response schema=%s", schema.__name__)
        return fallback

    def _coerce_schema(self, schema: type[BaseModel], payload: Any) -> BaseModel:
        if isinstance(payload, schema):
            return payload
        if isinstance(payload, BaseModel):
            return schema.model_validate(payload.model_dump())
        if isinstance(payload, dict):
            return schema.model_validate(payload)
        if isinstance(payload, str):
            return schema.model_validate_json(payload)
        raise TypeError(f"unsupported payload type: {type(payload)!r}")

    def _apply_ranking(
        self,
        destinations: list[Destination],
        ranking: DestinationRanking,
    ) -> list[Destination]:
        LOGGER.debug("applying llm ranking candidate_count=%d", len(destinations))
        destination_by_name = {destination.name: destination for destination in destinations}
        ranked_destinations: list[Destination] = []
        seen_names: set[str] = set()

        for ranked in sorted(ranking.ranked_destinations, key=lambda item: item.rank):
            destination = destination_by_name.get(ranked.name)
            if destination is None or destination.name in seen_names:
                continue
            ranked_destinations.append(
                Destination(
                    rank=len(ranked_destinations) + 1,
                    name=destination.name,
                    latitude=destination.latitude,
                    longitude=destination.longitude,
                    url=destination.url,
                )
            )
            seen_names.add(destination.name)

        for destination in destinations:
            if destination.name in seen_names:
                continue
            ranked_destinations.append(
                Destination(
                    rank=len(ranked_destinations) + 1,
                    name=destination.name,
                    latitude=destination.latitude,
                    longitude=destination.longitude,
                    url=destination.url,
                )
            )

        return ranked_destinations

    def _fallback_rank(self, destinations: Iterable[Destination]) -> list[Destination]:
        return [
            Destination(
                rank=index,
                name=destination.name,
                latitude=destination.latitude,
                longitude=destination.longitude,
                url=destination.url,
            )
            for index, destination in enumerate(destinations, start=1)
        ]

    def _build_preference_prompt(self, users: list[User]) -> str:
        bios = "\n".join(f"- {user.id}: {user.bio}" for user in users)
        include_food_types = "\n".join(f"- {food_type}" for food_type in AMAZON_INCLUDE_FOOD_TYPES)
        return (
            "You are helping choose lunch destinations for a group.\n"
            "Based on the following user bios, infer the three best food types for group lunch.\n"
            "Return JSON with keys include_food_types (list[str]) and reason (str).\n"
            "include_food_types must contain exactly three Amazon Location SearchNearby Filter.IncludeFoodTypes IDs.\n"
            "Do not return localized names, free-text cuisine names, or IDs outside this list.\n"
            "Choose three IDs that are each likely to return nearby restaurants for the whole group.\n"
            "Avoid near-duplicates when possible so the three searches cover broader options.\n"
            f"Allowed IncludeFoodTypes IDs:\n{include_food_types}\n"
            f"Users:\n{bios}"
        )

    def _build_ranking_prompt(self, users: list[User], destinations: list[Destination]) -> str:
        bios = "\n".join(f"- {user.id}: {user.bio}" for user in users)
        candidates = "\n".join(f"- {destination.name}" for destination in destinations)
        return (
            "You are ranking lunch destinations for a group.\n"
            "Return JSON with keys ranked_destinations (list of {name, rank}) and reason (str).\n"
            "Use the candidate names exactly as provided.\n"
            f"Users:\n{bios}\n"
            f"Candidates:\n{candidates}"
        )
