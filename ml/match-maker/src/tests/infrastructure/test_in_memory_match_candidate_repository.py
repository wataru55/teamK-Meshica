from datetime import UTC
from datetime import datetime

from matching.domain.model.ids import DepartmentId
from matching.domain.model.ids import TagId
from matching.domain.model.ids import UserId
from matching.infrastructure.in_memory_match_candidate_repository import InMemoryMatchCandidateRepository

_AS_OF = datetime(2026, 4, 17, 12, 0, 0, tzinfo=UTC)


def test_returns_only_registered_users() -> None:
    u1, u2 = UserId("u1"), UserId("u2")
    repo = InMemoryMatchCandidateRepository(leaf_departments={u1: DepartmentId("d-1")})
    result = repo.get_candidates([u1, u2], _AS_OF)
    assert u1 in result
    assert u2 not in result


def test_default_department_blesses_unknown_users() -> None:
    u1 = UserId("u1")
    repo = InMemoryMatchCandidateRepository(default_department=DepartmentId("unset"))
    result = repo.get_candidates([u1], _AS_OF)
    assert result[u1].leaf_department_id == DepartmentId("unset")
    assert result[u1].is_valid_for_scoring


def test_encounters_are_bidirectional_and_peer_filtered() -> None:
    u1, u2, u3 = UserId("u1"), UserId("u2"), UserId("u3")
    repo = InMemoryMatchCandidateRepository(
        leaf_departments={
            u1: DepartmentId("d-1"),
            u2: DepartmentId("d-2"),
            u3: DepartmentId("d-3"),
        },
        encounter_log=[(u1, u2, "party-1", _AS_OF)],
    )

    # Request には u3 を含めない → u1 の encounters に u3 は現れず、u2 のみ
    result = repo.get_candidates([u1, u2], _AS_OF)

    assert UserId("u2") in result[u1].encounters_by_peer
    assert UserId("u1") in result[u2].encounters_by_peer
    assert len(result[u1].encounters_by_peer[UserId("u2")]) == 1


def test_encounter_filtered_when_peer_not_in_request() -> None:
    u1, u2 = UserId("u1"), UserId("u2")
    repo = InMemoryMatchCandidateRepository(
        leaf_departments={u1: DepartmentId("d-1"), u2: DepartmentId("d-2")},
        encounter_log=[(u1, u2, "party-1", _AS_OF)],
    )
    # u1 単独リクエスト → peer (u2) は request になく filter される
    result = repo.get_candidates([u1], _AS_OF)
    assert result[u1].encounters_by_peer == {}


def test_invalid_leaf_department_preserved_as_none() -> None:
    u1 = UserId("u1")
    repo = InMemoryMatchCandidateRepository(leaf_departments={u1: None})
    result = repo.get_candidates([u1], _AS_OF)
    assert result[u1].leaf_department_id is None
    assert not result[u1].is_valid_for_scoring


def test_tags_returned_as_frozenset() -> None:
    u1 = UserId("u1")
    repo = InMemoryMatchCandidateRepository(
        leaf_departments={u1: DepartmentId("d-1")},
        daily_topic_tags={u1: frozenset({TagId("t1")})},
    )
    result = repo.get_candidates([u1], _AS_OF)
    assert result[u1].daily_topic_tag_ids == frozenset({TagId("t1")})
