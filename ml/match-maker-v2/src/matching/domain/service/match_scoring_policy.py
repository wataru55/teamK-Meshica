"""マッチングのスコアリング port (将来拡張点)。

将来:
  - 出会い回数ペナルティ (`EncounterFreshness`)
  - 距離ペナルティ (= 内部に `DistancePolicy` を持つ)
を組み合わせた `CompositeMatchScoringPolicy` を実装することで、
グルーピングや観測層がスコアを利用できる構造にする。
"""

from __future__ import annotations

from collections.abc import Sequence
from typing import Protocol
from typing import runtime_checkable

from matching.domain.model.user import User


@runtime_checkable
class MatchScoringPolicy(Protocol):
    """team (= 1 party のユーザー集合) に対してスコア[0.0, 1.0]を返す。"""

    def score(self, team: Sequence[User]) -> float: ...
