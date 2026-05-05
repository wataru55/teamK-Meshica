from __future__ import annotations

import operator
from datetime import datetime
from typing import Annotated

from langgraph.types import Overwrite
from typing_extensions import TypedDict

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User


class SearchNearbyDestinationState(TypedDict):
    """近傍目的地検索 workflow の状態を表す"""

    party_id: str
    users: list[User]
    start_at: datetime | None
    end_at: datetime | None
    price_level: int | None
    max_destination_count: int | None
    excluded_destination_names: list[str]
    center_latitude: float | None
    center_longitude: float | None
    include_food_types: list[str]
    food_type: str | None
    candidates: Annotated[list[Destination], operator.add]
    destinations: list[Destination]


class SearchNearbyDestinationStateUpdate(TypedDict, total=False):
    """近傍目的地検索 workflow の状態更新を表す"""

    center_latitude: float
    center_longitude: float
    include_food_types: list[str]
    candidates: list[Destination] | Overwrite
    destinations: list[Destination]
