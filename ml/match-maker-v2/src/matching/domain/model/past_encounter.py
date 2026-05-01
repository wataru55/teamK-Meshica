from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime

from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class PastEncounter:
    """過去に同じ party に同席したという 1 件の事実。

    `peer` は基準ユーザーから見た相手の `UserId`、`occurred_at` は party 確定時刻。
    `EncounterPolicy.weight` がこれらを受け取って重み (e.g. 指数減衰の和) を返す。
    """

    peer: UserId
    occurred_at: datetime

    def __post_init__(self) -> None:
        if self.occurred_at.tzinfo is None:
            raise ValueError("PastEncounter.occurred_at must be tz-aware")
