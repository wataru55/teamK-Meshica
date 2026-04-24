from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class Score:
    """マッチング品質を表す値で、常に ``[0.0, 1.0]`` に正規化される。

    ``CompatibilityScoringService`` によるペアごとの相性や、
    ``GroupHarmonyService.calc_harmony`` によるグループ内の調和（ペア平均など）に使う。
    値が大きいほど、現在有効なスコアリングポリシー下では適合度が高い。
    """

    value: float

    def __post_init__(self) -> None:
        if not (0.0 <= self.value <= 1.0):
            raise ValueError(f"Score must be in [0.0, 1.0], got {self.value}")
