from __future__ import annotations

from collections.abc import Callable
from collections.abc import Mapping
from datetime import datetime
from typing import Protocol
from typing import runtime_checkable

from matching.domain.model.atom import Atom
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


@runtime_checkable
class DistancePolicy(Protocol):
    """2 つの `Atom` 間の距離 (メートル) を返す。"""

    def distance_meters(self, a: Atom, b: Atom) -> float: ...


DistancePolicyFactory = Callable[[Mapping[UserId, User], datetime], DistancePolicy]
"""1 リクエスト分の `(users, as_of)` から `DistancePolicy` を組み立てる関数型。

stateless な haversine だけを使いたい場合は `lambda _u, _t: HaversineDistancePolicy()` で渡す。
"""
