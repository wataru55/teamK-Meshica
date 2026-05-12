from dataclasses import dataclass
from datetime import datetime
from enum import Enum


@dataclass(frozen=True, slots=True)
class User:
    """目的地選択に参加するユーザーを表す"""

    id: str
    bio: str
    latitude: float
    longitude: float


@dataclass(frozen=True, slots=True)
class Party:
    """ユーザーの集合であるパーティ"""

    id: str
    users: list[User]


class PriceLevel(Enum):
    """目的地の価格帯"""

    FREE = 0
    INEXPENSIVE = 1
    MODERATE = 2
    EXPENSIVE = 3
    VERY_EXPENSIVE = 4


class DayOfWeek(Enum):
    """目的地の営業日"""

    MONDAY = 0
    TUESDAY = 1
    WEDNESDAY = 2
    THURSDAY = 3
    FRIDAY = 4
    SATURDAY = 5
    SUNDAY = 6


@dataclass(frozen=True, slots=True)
class OpeningHours:
    """目的地の営業時間"""

    day: DayOfWeek
    open: datetime
    close: datetime


@dataclass(frozen=True, slots=True)
class Destination:
    """推薦結果として返す目的地"""

    rank: int
    name: str
    latitude: float
    longitude: float
    url: str
    opening_hours: list[OpeningHours] | None
    rating: float | None
    rating_count: int | None
    review: str | None
    place_id: str = ""
    image_url: str = ""
    photo_name: str = ""
