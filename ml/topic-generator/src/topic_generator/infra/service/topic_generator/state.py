from typing_extensions import TypedDict

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic


class GenerateTopicState(TypedDict):
    """トピックジェネレーターの状態を表す"""

    bios: list[Bio]
    topic_count: int
    topics: list[Topic]
