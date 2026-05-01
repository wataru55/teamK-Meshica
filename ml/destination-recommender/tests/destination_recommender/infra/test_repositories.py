from dataclasses import dataclass
from typing import Any

import pytest

from destination_recommender.domain.entities import User
from destination_recommender.infra.repositories import UserRepository
from destination_recommender.infra.repositories import _build_user_repository

PARTY_ID = "party-1"


@dataclass(frozen=True, slots=True)
class _UserRow:
    id: str
    bio: str
    latitude: float
    longitude: float


class _Result:
    def __init__(self, rows: list[_UserRow]) -> None:
        self._rows = rows

    def fetchall(self) -> list[_UserRow]:
        return self._rows


class _Connection:
    def __init__(self, rows: list[_UserRow]) -> None:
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
    def __init__(self, rows: list[_UserRow]) -> None:
        self.connection = _Connection(rows)

    def connect(self) -> _Connection:
        return self.connection


class TestUserRepository:
    def test_get_users_by_party_id_returns_active_members_from_database(self) -> None:
        """[正常系] DBから対象partyのactive userを参加順で返す"""
        engine = _Engine(
            [
                _UserRow(
                    id="user-2",
                    bio="静かな和食店が好き",
                    latitude=35.658,
                    longitude=139.7454,
                ),
                _UserRow(
                    id="user-1",
                    bio="カフェが好き",
                    latitude=35.6812,
                    longitude=139.7671,
                ),
            ]
        )
        repository = UserRepository(db_engine=engine)

        assert repository.get_users_by_party_id(PARTY_ID) == [
            User(
                id="user-2",
                bio="静かな和食店が好き",
                latitude=35.658,
                longitude=139.7454,
            ),
            User(
                id="user-1",
                bio="カフェが好き",
                latitude=35.6812,
                longitude=139.7671,
            ),
        ]
        assert engine.connection.received_params == {"party_id": PARTY_ID}
        assert engine.connection.received_query is not None
        assert "ST_Y(CAST(users.location AS geometry)) AS latitude" in engine.connection.received_query
        assert "ST_X(CAST(users.location AS geometry)) AS longitude" in engine.connection.received_query
        assert "users.location IS NOT NULL" in engine.connection.received_query

    def test_get_users_by_party_id_returns_empty_for_unknown_party(self) -> None:
        """[正常系] 対象partyに所属ユーザーがいなければ空配列を返す"""
        repository = UserRepository(db_engine=_Engine([]))

        assert repository.get_users_by_party_id("unknown-party") == []


class TestBuildUserRepository:
    def test_builds_sqlalchemy_repository_with_database_url(self, tmp_path) -> None:
        """[正常系] DB URL があれば SQLAlchemy repository を作成できる"""
        database_url = f"sqlite:///{tmp_path / 'destination-recommender.db'}"

        repository = _build_user_repository(provider="sqlalchemy", database_url=database_url)

        assert isinstance(repository, UserRepository)

    def test_rejects_sqlalchemy_without_database_url(self) -> None:
        """[異常系] DB URL なしはエラーにする"""
        with pytest.raises(ValueError, match="database_url is required"):
            _build_user_repository(provider="sqlalchemy")

    def test_rejects_dummy_provider(self) -> None:
        """[異常系] dummy provider は使わない"""
        with pytest.raises(ValueError, match="Unsupported USER_REPOSITORY_PROVIDER"):
            _build_user_repository(provider="dummy")

    def test_rejects_unknown_provider(self) -> None:
        """[異常系] 未対応 provider はエラーにする"""
        with pytest.raises(ValueError, match="Unsupported USER_REPOSITORY_PROVIDER"):
            _build_user_repository(provider="unknown")
