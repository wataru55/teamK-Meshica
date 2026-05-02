from typing import Protocol

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic


class ITopicGeneratorService(Protocol):
    """トピックジェネレーターのオーケストレーションを定義するインターフェース"""

    def generate_topic(self, bios: list[Bio], topic_count: int) -> list[Topic]:
        """与えられたプロフィール文から複数のトピックを生成する"""
        raise NotImplementedError
