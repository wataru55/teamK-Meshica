from sqlalchemy import create_engine
from sqlalchemy import text
from sqlalchemy.engine import Engine

from destination_recommender.domain.entities import User
from destination_recommender.domain.repositories import IUserRepository
from destination_recommender.utils.logger import get_logger

DUMMY_USERS: list[User] = [
    User(
        id="1",
        bio="肉が好きなエンジニア",
        latitude=35.6627,
        longitude=139.6955,
    ),
    User(
        id="2",
        bio="ハンバーグが好きなエンジニア",
        latitude=35.6627,
        longitude=139.6955,
    ),
    User(
        id="3",
        bio="カフェが好きなエンジニア",
        latitude=35.6627,
        longitude=139.6955,
    ),
]

logger = get_logger(__name__)


class DummyUserRepository(IUserRepository):
    """固定のダミーユーザーを返すリポジトリ"""

    def get_users_by_party_id(self, party_id: str) -> list[User]:
        """指定パーティーに対してダミーユーザーを返す"""
        logger.debug(f"returning dummy users party_id={party_id} user_count={len(DUMMY_USERS)}")
        return DUMMY_USERS


class UserRepository(IUserRepository):
    """SQLAlchemy 経由でユーザーを取得するリポジトリ"""

    def __init__(self, db_engine: Engine) -> None:
        """利用するデータベースエンジンを保持する"""
        self._db_engine = db_engine

    def get_users_by_party_id(self, party_id: str) -> list[User]:
        """指定パーティーに属するユーザーをデータベースから取得する"""
        with self._db_engine.connect() as conn:
            users = conn.execute(
                text(
                    """
                    SELECT
                        users.id,
                        users.bio,
                        users.latitude,
                        users.longitude
                    FROM users
                    INNER JOIN party_memberships
                        ON party_memberships.user_id = users.id
                    WHERE party_memberships.party_id = :party_id
                        AND users.is_active = TRUE
                    ORDER BY party_memberships.created_at, users.created_at
                    """
                ),
                {"party_id": party_id},
            ).fetchall()
            logger.info(f"UserRepository.get_users_by_party_id completed: party_id={party_id}, len(users)={len(users)}")
            return [User(id=user.id, bio=user.bio, latitude=user.latitude, longitude=user.longitude) for user in users]


def _build_user_repository(
    *,
    provider: str,
    database_url: str | None = None,
) -> IUserRepository:
    """設定に応じたユーザーリポジトリを構築する"""
    if provider == "dummy":
        logger.warning("using dummy user repository")
        return DummyUserRepository()
    if provider == "sqlalchemy":
        if not database_url:
            raise ValueError("database_url is required for USER_REPOSITORY_PROVIDER=sqlalchemy")
        try:
            db_engine = create_engine(database_url)
            with db_engine.connect():
                logger.info("UserRepository successfully connected to database")
        except Exception as exc:
            logger.exception(f"UserRepository failed to connect to database: {exc}")
            raise ValueError(f"failed to connect to database: {exc}") from exc
        logger.info("Using sqlalchemy user repository")
        return UserRepository(db_engine=db_engine)
    raise ValueError(f"Unsupported USER_REPOSITORY_PROVIDER: {provider}")
