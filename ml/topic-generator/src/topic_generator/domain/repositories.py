from typing import Protocol

from topic_generator.domain.entities import Bio


class IUserRepository(Protocol):
    """ユーザー情報取得を定義するインターフェース"""

    def get_bios_by_party_id(self, party_id: str) -> list[Bio]:
        """指定パーティに属するユーザーのプロフィール文を取得する"""
        raise NotImplementedError
