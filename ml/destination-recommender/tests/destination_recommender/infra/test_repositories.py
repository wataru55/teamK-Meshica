from pathlib import Path

import pytest
from sqlalchemy import create_engine
from sqlalchemy import text

from destination_recommender.domain.entities import User
from destination_recommender.infra.repositories import UserRepository
from destination_recommender.infra.repositories import _build_user_repository

PARTY_ID = "party-1"


@pytest.fixture
def database_url(tmp_path: Path) -> str:
    """UserRepository が参照するテーブルを持つ一時DB URLを返す"""
    url = f"sqlite:///{tmp_path / 'destination-recommender.db'}"
    engine = create_engine(url)
    with engine.begin() as conn:
        conn.execute(
            text(
                """
                CREATE TABLE users (
                    id TEXT PRIMARY KEY,
                    bio TEXT NOT NULL,
                    latitude REAL NOT NULL,
                    longitude REAL NOT NULL,
                    is_active BOOLEAN NOT NULL,
                    created_at TEXT NOT NULL
                )
                """
            )
        )
        conn.execute(
            text(
                """
                CREATE TABLE party_memberships (
                    party_id TEXT NOT NULL,
                    user_id TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    PRIMARY KEY (party_id, user_id)
                )
                """
            )
        )
        conn.execute(
            text(
                """
                INSERT INTO users (
                    id,
                    bio,
                    latitude,
                    longitude,
                    is_active,
                    created_at
                )
                VALUES (
                    :id,
                    :bio,
                    :latitude,
                    :longitude,
                    :is_active,
                    :created_at
                )
                """
            ),
            [
                {
                    "id": "user-1",
                    "bio": "カフェが好き",
                    "latitude": 35.6812,
                    "longitude": 139.7671,
                    "is_active": True,
                    "created_at": "2026-04-01T10:00:00",
                },
                {
                    "id": "user-2",
                    "bio": "静かな和食店が好き",
                    "latitude": 35.658,
                    "longitude": 139.7454,
                    "is_active": True,
                    "created_at": "2026-04-01T10:01:00",
                },
                {
                    "id": "inactive-user",
                    "bio": "非アクティブユーザー",
                    "latitude": 35.0,
                    "longitude": 139.0,
                    "is_active": False,
                    "created_at": "2026-04-01T10:02:00",
                },
                {
                    "id": "other-party-user",
                    "bio": "別パーティーのユーザー",
                    "latitude": 35.7,
                    "longitude": 139.8,
                    "is_active": True,
                    "created_at": "2026-04-01T10:03:00",
                },
            ],
        )
        conn.execute(
            text(
                """
                INSERT INTO party_memberships (
                    party_id,
                    user_id,
                    created_at
                )
                VALUES (
                    :party_id,
                    :user_id,
                    :created_at
                )
                """
            ),
            [
                {
                    "party_id": PARTY_ID,
                    "user_id": "user-2",
                    "created_at": "2026-04-01T11:00:00",
                },
                {
                    "party_id": PARTY_ID,
                    "user_id": "user-1",
                    "created_at": "2026-04-01T11:01:00",
                },
                {
                    "party_id": PARTY_ID,
                    "user_id": "inactive-user",
                    "created_at": "2026-04-01T11:02:00",
                },
                {
                    "party_id": "party-2",
                    "user_id": "other-party-user",
                    "created_at": "2026-04-01T11:03:00",
                },
            ],
        )
    engine.dispose()
    return url


class TestUserRepository:
    def test_get_users_by_party_id_returns_active_members_from_database(self, database_url: str) -> None:
        """[正常系] DBから対象partyのactive userを参加順で返す"""
        repository = _build_user_repository(provider="sqlalchemy", database_url=database_url)

        assert isinstance(repository, UserRepository)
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

    def test_get_users_by_party_id_returns_empty_for_unknown_party(self, database_url: str) -> None:
        """[正常系] 対象partyに所属ユーザーがいなければ空配列を返す"""
        repository = _build_user_repository(provider="sqlalchemy", database_url=database_url)

        assert repository.get_users_by_party_id("unknown-party") == []


class TestBuildUserRepository:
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
