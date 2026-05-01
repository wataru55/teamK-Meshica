from __future__ import annotations

from collections.abc import Mapping
from collections.abc import Sequence
from datetime import datetime
from typing import Protocol
from typing import runtime_checkable

from matching.domain.model.region import Region
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


@runtime_checkable
class UserRepository(Protocol):
    def find_in_regions(
        self,
        user_ids: Sequence[UserId],
        regions: Sequence[Region],
        as_of: datetime,
    ) -> Mapping[UserId, User]:
        """`user_ids` のうち `regions` のいずれかに該当する User を返す。

        各 User の `region_id` には所属 region が設定される。いずれの region にも該当しない
        user (location が NULL / 半径外) は返り値に含めない。
        """
