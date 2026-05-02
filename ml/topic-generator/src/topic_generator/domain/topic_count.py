MIN_TOPIC_COUNT = 1
MAX_TOPIC_COUNT = 10


def validate_topic_count(topic_count: int) -> None:
    """生成するトピック数が有効範囲内か検証する"""
    if topic_count < MIN_TOPIC_COUNT or topic_count > MAX_TOPIC_COUNT:
        raise ValueError("topic_count must be between 1 and 10")
