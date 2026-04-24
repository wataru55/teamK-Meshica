from matching.domain.model.ids import TagId


def tag_affinity(
    tags_a: frozenset[TagId],
    tags_b: frozenset[TagId],
    empty_score: float,
) -> float:
    """2 つの tag 集合間の Jaccard 類似度を返す汎用 primitive。"""
    union = tags_a | tags_b
    if not union:
        return empty_score
    intersection = tags_a & tags_b
    return len(intersection) / len(union)
