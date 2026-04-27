from typing import Protocol

from destination_recommender.domain.entities import User


class IUserRepository(Protocol):
    """ユーザーリポジトリのインターフェース"""

    def get_users_by_party_id(self, party_id: str) -> list[User]:
        """指定されたパーティに属するユーザーを取得する"""
        raise NotImplementedError
