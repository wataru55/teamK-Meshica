from sqlalchemy import text
from sqlalchemy.engine import Engine

from destination_recommender.domain.entities import User
from destination_recommender.domain.repositories import IUserRepository
from destination_recommender.infra.logger import get_logger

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

LOGGER = get_logger(__name__)


class DummyUserRepository(IUserRepository):
    def get_users_by_party_id(self, party_id: str) -> list[User]:
        LOGGER.debug("returning dummy users party_id=%s user_count=%d", party_id, len(DUMMY_USERS))
        return DUMMY_USERS


class UserRepository(IUserRepository):
    def __init__(self, db_engine: Engine) -> None:
        self._db_engine = db_engine

    def get_users_by_party_id(self, party_id: str) -> list[User]:
        with self._db_engine.connect() as conn:
            users = conn.execute(
                text("SELECT * FROM users WHERE party_id = :party_id"), {"party_id": party_id}
            ).fetchall()
            LOGGER.info("loaded users from database party_id=%s user_count=%d", party_id, len(users))
            return [User(id=user.id, bio=user.bio, latitude=user.latitude, longitude=user.longitude) for user in users]
