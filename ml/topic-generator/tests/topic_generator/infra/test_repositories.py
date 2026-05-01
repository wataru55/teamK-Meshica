from dataclasses import dataclass
from typing import Any

import pytest

from topic_generator.domain.entities import Bio
from topic_generator.infra.repositories import UserRepository
from topic_generator.infra.repositories import _build_user_repository

PARTY_ID = "party-1"


@dataclass(frozen=True, slots=True)
class _BioRow:
    bio: str


class _Result:
    def __init__(self, rows: list[_BioRow]) -> None:
        self._rows = rows

    def fetchall(self) -> list[_BioRow]:
        return self._rows


class _Connection:
    def __init__(self, rows: list[_BioRow]) -> None:
        self._rows = rows
        self.received_query: str | None = None
        self.received_params: dict[str, Any] | None = None

    def __enter__(self) -> "_Connection":
        return self

    def __exit__(self, *_args: object) -> None:
        return None

    def execute(self, query: Any, params: dict[str, Any]) -> _Result:
        self.received_query = str(query)
        self.received_params = params
        return _Result(self._rows)


class _Engine:
    def __init__(self, rows: list[_BioRow]) -> None:
        self.connection = _Connection(rows)

    def connect(self) -> _Connection:
        return self.connection


class TestUserRepository:
    def test_get_bios_by_party_id_returns_active_member_bios(self) -> None:
        """[正常系] DBから対象partyのactive userのbioを参加順で返す"""
        engine = _Engine([_BioRow("生成AIに関心があります"), _BioRow("ランチ開拓が好きです")])
        repository = UserRepository(db_engine=engine)

        assert repository.get_bios_by_party_id(PARTY_ID) == [
            Bio(text="生成AIに関心があります"),
            Bio(text="ランチ開拓が好きです"),
        ]
        assert engine.connection.received_params == {"party_id": PARTY_ID}
        assert engine.connection.received_query is not None
        assert "BTRIM(users.bio) AS bio" in engine.connection.received_query
        assert "INNER JOIN party_memberships" in engine.connection.received_query
        assert "users.is_active = TRUE" in engine.connection.received_query
        assert "BTRIM(users.bio) <> ''" in engine.connection.received_query

    def test_get_bios_by_party_id_returns_empty_for_unknown_party(self) -> None:
        """[正常系] 対象partyにbioがなければ空配列を返す"""
        repository = UserRepository(db_engine=_Engine([]))

        assert repository.get_bios_by_party_id("unknown-party") == []


class TestBuildUserRepository:
    def test_builds_sqlalchemy_repository_with_database_url(self, tmp_path) -> None:
        """[正常系] DB URL があれば SQLAlchemy repository を作成できる"""
        database_url = f"sqlite:///{tmp_path / 'topic-generator.db'}"

        repository = _build_user_repository(provider="sqlalchemy", database_url=database_url)

        assert isinstance(repository, UserRepository)

    def test_rejects_sqlalchemy_without_database_url(self) -> None:
        """[異常系] DB URL なしはエラーにする"""
        with pytest.raises(ValueError, match="database_url is required"):
            _build_user_repository(provider="sqlalchemy")

    def test_rejects_unknown_provider(self) -> None:
        """[異常系] 未対応 provider はエラーにする"""
        with pytest.raises(ValueError, match="Unsupported USER_REPOSITORY_PROVIDER"):
            _build_user_repository(provider="unknown")
