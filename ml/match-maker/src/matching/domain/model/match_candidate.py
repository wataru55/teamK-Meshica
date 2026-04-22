from collections.abc import Mapping
from dataclasses import dataclass
from dataclasses import field

from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId
from matching.domain.model.past_encounter import PastEncounter


@dataclass(frozen=True, slots=True)
class MatchCandidate:
    user_id: UserId
    leaf_department_id: DepartmentId | None
    daily_topic_tag_ids: frozenset[TagId] = field(default_factory=frozenset)
    profile_topic_tag_ids: frozenset[TagId] = field(default_factory=frozenset)
    encounters_by_peer: Mapping[UserId, tuple[PastEncounter, ...]] = field(default_factory=dict)

    @property
    def is_valid_for_scoring(self) -> bool:
        return self.leaf_department_id is not None
