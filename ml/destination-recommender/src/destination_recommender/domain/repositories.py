from typing import Protocol

from destination_recommender.domain.entities import User


class IUserRepository(Protocol):
    def get_users_by_party_id(self, party_id: str) -> list[User]:
        """party_idに属するユーザーを取得する"""
        raise NotImplementedError
