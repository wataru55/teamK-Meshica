from __future__ import annotations

import random

from pydantic import BaseModel
from pydantic import Field

from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationStateUpdate
from destination_recommender.infra.service.destination_recommender.tools.llm import ILLM
from destination_recommender.infra.service.destination_recommender.tools.search_nearby import (
    GooglePlacesNearbyDestination,
)
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class DestinationTypeSelection(BaseModel):
    """選択された food type 群を表す"""

    include_food_types: list[str] = Field(min_length=3, max_length=3)
    reason: str = ""


class DestinationTypeSelectorNode:
    """LLM を使って food type を選択する node を表す"""

    _DEFAULT_TYPE_SELECTOR_PROMPT_TEMPLATE = (
        "You are helping choose lunch destinations for a group.\n"
        "Based on the following user bios, infer the three best food types for group lunch.\n"
        "Return JSON with keys include_food_types (list[str]) and reason (str).\n"
        "include_food_types must contain exactly three {filter_name} IDs.\n"
        "Do not return localized names, free-text cuisine names, or IDs outside this list.\n"
        "Choose three IDs that are each likely to return nearby restaurants for the whole group.\n"
        "Avoid near-duplicates when possible so the three searches cover broader options.\n"
        "Allowed IncludeFoodTypes IDs:\n{include_food_types}\n"
        "Excluded destination names:\n{excluded_destinations}\n"
        "When excluded destination names are present, infer likely cuisines, food categories, and genres from "
        "those store names, then NEVER choose matching food type IDs.\n"
        "This exclusion is a hard constraint and must take priority over user bios, even when some users seem to "
        "prefer the inferred genre.\n"
        "Instead, choose surprising but still plausible alternative food type IDs that broaden the search space "
        "for the group lunch.\n"
        "Users:\n{bios}"
    )

    def __init__(
        self,
        llm: ILLM,
    ) -> None:
        """type selector に必要な依存を初期化する"""
        self._llm = llm

    def _build_type_selector_prompt(
        self,
        users: list[User],
        excluded_destination_names: list[str],
    ) -> str:
        """type selector 用のプロンプトを組み立てる"""
        bios = "\n".join(f"- {user.id}: {user.bio}" for user in users)
        include_food_types = "\n".join(
            f"- {food_type}" for food_type in GooglePlacesNearbyDestination.SUPPORTED_FOOD_TYPES
        )
        excluded_destinations = (
            "\n".join(f"- {destination_name}" for destination_name in excluded_destination_names)
            if excluded_destination_names
            else "- None"
        )
        return self._DEFAULT_TYPE_SELECTOR_PROMPT_TEMPLATE.format(
            filter_name=GooglePlacesNearbyDestination.FILTER_NAME,
            include_food_types=include_food_types,
            excluded_destinations=excluded_destinations,
            bios=bios,
        )

    def _validate_type_selection(self, type_selection: DestinationTypeSelection) -> None:
        """選択結果が許可された food type のみか検証する"""
        supported_food_types = set(GooglePlacesNearbyDestination.SUPPORTED_FOOD_TYPES)
        invalid_food_types = [
            food_type for food_type in type_selection.include_food_types if food_type not in supported_food_types
        ]
        if invalid_food_types:
            raise ValueError(f"unsupported food types: {invalid_food_types}")

    def generate(
        self,
        users: list[User],
        excluded_destination_names: list[str] | None = None,
    ) -> DestinationTypeSelection:
        """ユーザー情報から food type を生成する"""
        prompt = self._build_type_selector_prompt(users, excluded_destination_names or [])
        type_selection = self._llm.invoke_structured(
            prompt=prompt,
            schema=DestinationTypeSelection,
            allowed_food_types=GooglePlacesNearbyDestination.SUPPORTED_FOOD_TYPES,
            excluded_destination_names=excluded_destination_names or [],
            users=users,
        )
        self._validate_type_selection(type_selection)
        return type_selection

    def _build_fallback_type_selection(self) -> DestinationTypeSelection:
        """LLM 失敗時の fallback food type を生成する"""
        return DestinationTypeSelection(
            include_food_types=random.sample(GooglePlacesNearbyDestination.SUPPORTED_FOOD_TYPES, k=3),
            reason="fallback due to llm failure",
        )

    def run(self, state: SearchNearbyDestinationState) -> SearchNearbyDestinationStateUpdate:
        """検索に使う food type 一覧を選択する"""
        try:
            type_selection = self.generate(state["users"], state["excluded_destination_names"])
        except Exception as exc:
            type_selection = self._build_fallback_type_selection()
            logger.warning(
                f"DestinationTypeSelectorNode fallback triggered party_id={state['party_id']}, "
                f"include_food_types={type_selection.include_food_types}, error={exc}",
            )
        logger.info(
            f"DestinationTypeSelectorNode completed: party_id={state['party_id']}, "
            f"include_food_types={type_selection.include_food_types}",
        )
        return {"include_food_types": type_selection.include_food_types}
