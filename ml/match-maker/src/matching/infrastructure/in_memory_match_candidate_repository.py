from collections import defaultdict
from collections.abc import Mapping
from collections.abc import Sequence
from datetime import datetime

from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate
from matching.domain.model.past_encounter import PastEncounter


class InMemoryMatchCandidateRepository:
    """テスト / Phase1 暫定用。`default_department` が指定されると未登録ユーザーも
    valid 扱いにする（SqlMatchCandidateRepository 置換時に不要になる抜け道）。
    """

    def __init__(
        self,
        leaf_departments: Mapping[UserId, DepartmentId | None] | None = None,
        daily_topic_tags: Mapping[UserId, frozenset[TagId]] | None = None,
        profile_topic_tags: Mapping[UserId, frozenset[TagId]] | None = None,
        encounter_log: Sequence[tuple[UserId, UserId, str, datetime]] | None = None,
        default_department: DepartmentId | None = None,
    ) -> None:
        self._leaf_departments: dict[UserId, DepartmentId | None] = dict(leaf_departments or {})
        self._daily: dict[UserId, frozenset[TagId]] = dict(daily_topic_tags or {})
        self._profile: dict[UserId, frozenset[TagId]] = dict(profile_topic_tags or {})
        self._encounters: dict[UserId, dict[UserId, list[PastEncounter]]] = defaultdict(lambda: defaultdict(list))
        for a, b, party_id, occurred_at in encounter_log or []:
            self._encounters[a][b].append(PastEncounter(peer=b, party_id=party_id, occurred_at=occurred_at))
            self._encounters[b][a].append(PastEncounter(peer=a, party_id=party_id, occurred_at=occurred_at))
        self._default_department = default_department

    def get_candidates(
        self,
        user_ids: Sequence[UserId],
        as_of: datetime,  # noqa: ARG002
    ) -> Mapping[UserId, MatchCandidate]:
        request_user_set = set(user_ids)
        result: dict[UserId, MatchCandidate] = {}
        for uid in user_ids:
            if uid in self._leaf_departments:
                dept = self._leaf_departments[uid]
            elif self._default_department is not None:
                dept = self._default_department
            else:
                continue
            filtered_encounters: dict[UserId, tuple[PastEncounter, ...]] = {}
            for peer, events in self._encounters.get(uid, {}).items():
                if peer in request_user_set:
                    filtered_encounters[peer] = tuple(events)
            result[uid] = MatchCandidate(
                user_id=uid,
                leaf_department_id=dept,
                daily_topic_tag_ids=self._daily.get(uid, frozenset()),
                profile_topic_tag_ids=self._profile.get(uid, frozenset()),
                encounters_by_peer=filtered_encounters,
            )
        return result
