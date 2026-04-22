from dataclasses import dataclass
from datetime import datetime

from matching.domain.model.ids import UserId


@dataclass(frozen=True, slots=True)
class PastEncounter:
    peer: UserId
    party_id: str
    occurred_at: datetime

    def __post_init__(self) -> None:
        if not self.party_id:
            raise ValueError("PastEncounter.party_id must be non-empty")
