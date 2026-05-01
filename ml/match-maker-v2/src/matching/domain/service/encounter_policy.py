from __future__ import annotations

from collections.abc import Sequence
from datetime import datetime
from typing import Protocol
from typing import runtime_checkable

from matching.domain.model.past_encounter import PastEncounter


@runtime_checkable
class EncounterPolicy(Protocol):
    """過去同席履歴 1 ペア分を実数の重みに集約する port。

    `weight` の意味付け:
      - 0.0           : 一度も会っていない / window 外しか無い
      - 1.0 に近い    : 直近 1 回程度同席
      - 1.0 を超える  : 直近に複数回同席
    """

    def weight(self, encounters: Sequence[PastEncounter], as_of: datetime) -> float: ...
