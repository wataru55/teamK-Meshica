# 2026-04-22 Buddy Random Matchmaking Plan

## 背景

- `proto/internal/matchmaking/v1/matching.proto` には `buddy_groups` と `unmatched_buddy_ids` が追加済みで、ML / backend 側の generated code もすでに最新 schema に追従している前提
- 一方で `ml/match-maker/src/matching/` の random 実装は旧 schema 前提のまま
- 現 random algorithm は `user_ids` だけをランダムシャッフルし、`min=3`, `target=4` で均等分割する実装であり、buddy を 1 単位として扱えない
- buddy 対応では「single user 1人」と「buddy 2人組」を同じシャッフル単位として扱いながら、最終 party 人数を必ず `4..6` に収める必要がある

## 決定済み要件

- 今回の buddy は `2人固定`
- 最終 party の人数制約は unit 数ではなく **人数ベース**
- party size は `min=4`, `target=4`, `max=6`
- random algorithm は `single user` と `buddy` を同じ 1 単位としてシャッフルする
- buddy は絶対に分割しない
- unmatched は
  - single user: `unmatched_user_ids`
  - buddy: `unmatched_buddy_ids`
- buddy の individual user は `unmatched_user_ids` に入れない
- 採用 buddy 総数 `B'` の方針は **`B' = B_max`** (buddy をできるだけ救う、unmatched は single に寄る)
- 以下の入力バリデーションは backend 側が担う
  - `user_ids` と `buddy_groups` 間の重複 user
  - buddy_groups 間の重複 user
  - 1人だけの buddy group
- response は現状どおり `Party.user_ids` のみで十分

## ゴール

- random algorithm を buddy 対応にする
- party size `4..6` と buddy 非分割を同時に満たす
- unit test / service test を追加する

## 非ゴール

- proto の再生成 (generated code はすでに最新の前提)
- backend caller の変更
- backend 側入力バリデーションの実装変更
- greedy algorithm の buddy 対応
- response schema の追加変更

## 現状差分

- `[proto/internal/matchmaking/v1/matching.proto](/Users/s30000/Downloads/fresh26-team-k/proto/internal/matchmaking/v1/matching.proto)` は buddy 対応済み (generated code も追従済みの前提)
- domain model はすでに buddy 対応済み
  - `[matching/domain/model/buddy_group.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/domain/model/buddy_group.py)`: `BuddyGroup(buddy_id, user_ids)` (2 人固定 invariant)
  - `[matching/domain/model/grouping_result.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/domain/model/grouping_result.py)`: `GroupingResult(parties, unmatched_user_ids, unmatched_buddy_ids)`
  - `[matching/domain/model/ids.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/domain/model/ids.py)`: `UserId`, `BuddyId`
- interface 層もすでに buddy 対応済み
  - `[matching/interface/mapper.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/interface/mapper.py)`: `to_buddy_groups` / `to_response` で buddy / unmatched_buddy_ids を扱う
  - `[matching/interface/servicer.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/interface/servicer.py)`: request から `buddy_groups` を読み use_case に渡している
- application 層もすでに buddy 対応済み
  - `[matching/application/create_matches_use_case.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/application/create_matches_use_case.py)`: `execute(user_ids, as_of, buddy_groups)` で buddy ごとの validity check + invalid buddy を `unmatched_buddy_ids` に流す
  - `[matching/application/grouping_algorithm_port.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/application/grouping_algorithm_port.py)`: `group(candidates, as_of, buddy_groups) -> GroupingResult`
- 一方、infrastructure の random algorithm は **buddy 未対応**
  - `[matching/infrastructure/random_grouping_algorithm.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/infrastructure/random_grouping_algorithm.py)`: `group()` が古い 2-tuple `(parties, unmatched_user_ids)` を返している (Protocol の `GroupingResult` 戻り値と齟齬)、`buddy_groups` 引数を無視、`min=3 / target=4` で均等分割
- party size 定数: `[matching/domain/model/group_size.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/src/matching/domain/model/group_size.py)` に `MIN_SIZE=3`, `MAX_SIZE=6`、`TARGET_SIZE` は random algorithm 内に直書き
- 既存テストは buddy ケースと `4..6` 制約をカバーしていない

## アルゴリズム設計

### 名称

`ShuffleThenPack`

- `Shuffle`: single / buddy を同じ atom 単位で 1 本にシャッフルし、その順位を「採用優先度」として保持
- `Pack`: 各 size_plan に対して per-party の buddy 数 `b_i` を **代数的に決定** し、shuffle 順 cursor で詰める

### 鍵となる観察

- 全 atom は size 1 (single) または size 2 (buddy) の 2 種類しかない
- `size_plan = [s_1, ..., s_k]` を固定すると、各 party `i` に詰める buddy 数 `b_i` を決めれば single 数は `s_i - 2·b_i` に一意決定
- 決めるべき変数は per-party の `b_i` のみで、subset 列挙や pack backtracking は不要

### 計算量

| 段階 | オーダ |
|---|---|
| size_plan 列挙 | `O(N²)` |
| feasibility check (per plan) | `O(k)` |
| per-party 割付 | `O(k log k)` |
| atom 流し込み | `O(N)` |
| **全体** | **`O(N³)`** |

### 入出力モデル

- 内部表現は 2 つの list に分解する
  - `shuffled_singles: list[SingleAtom]` (size 1)
  - `shuffled_buddies: list[BuddyAtom]` (size 2)
- gRPC request の `user_ids` と `buddy_groups` を atom 化し、**type 別に独立 shuffle** する
  - 下流の `assemble_result` が per-type cursor で消費するため、`single + buddy` を 1 本にして shuffle するのと結果分布は同値
  - buddy を「分割しない 1 atom」として扱う点で要件「同じ 1 単位としてシャッフル」を満たす
- 各 list の **先頭ほど採用優先度が高い**

### 目的関数の優先順位

1. buddy を分割しない (atom 単位を必ず守る)
2. 各 party の人数を必ず `4..6` に収める
3. matched participant 数を最大化する
4. 同条件なら `target=4` に近い構成を優先する

### party size 構成の探索

- 総参加人数 `N` に対し、`4`, `5`, `6` の和で表せる matched 人数 `M` を `M = N, N-1, ..., 4` の順で生成
- 各 `M` 内では size 4 多 → size 5 多 → size 6 少 の順にソート
- 例:
  - `N=4` -> `[4]`
  - `N=7` -> `[4]` + unmatched `3`
  - `N=8` -> `[4,4]`
  - `N=9` -> `[4,5]`
  - `N=10` -> `[4,6]` (priority key `(-1,0,1)` < `[5,5]` の `(0,-2,0)`)
  - `N=11` -> `[5,6]`
  - `N=12` -> `[4,4,4]`

### buddy 数の決定 (feasibility check)

各 size_plan に対し以下の 1 次元 feasibility check で詰め込み可否が確定する:

```
matched_people  M  = sum(size_plan)
available_singles  S
available_buddies  B
per_party_max[i]   = size_plan[i] // 2

B_min = max(0, ceil((M - S) / 2))
B_max = min(B, sum(per_party_max))
feasible ⇔ B_min ≤ B_max
```

- feasible なら採用 buddy 総数 `B' = B_max` (決定済み方針)
- per-party `b_i` を「収容量が大きい party から詰める」greedy で割付 (`sum(per_party_max) ≥ B'` が保証されるので必ず成立)
- single 数は `size_plan[i] - 2·b_i` で一意決定

### atom の流し込み

- per-party の `(b_i, single_i)` が決まったら、shuffle 順 cursor で先頭から消費
- 各 party = `shuffled_buddies[b_cursor : b_cursor + b_i]` + `shuffled_singles[s_cursor : s_cursor + single_i]`
- 末尾の余り atom がそのまま unmatched

### unmatched の決定

- shuffled_singles の cursor 以降 → `unmatched_user_ids`
- shuffled_buddies の cursor 以降 → `unmatched_buddy_ids` (`buddy_id` のみ)
- buddy member の user は決して `unmatched_user_ids` に入らない

### 全候補 infeasible / 入力不足時

- `total_people < MIN_SIZE` で早期 return
- candidate list を最後まで走査しても feasible plan が無い場合は `parties=[]` + 全 atom unmatched を返す
- これは **例外ではなく正常 response**。caller 側で「matched が 0」を検知する責務

### 擬似コード (実装の正本)

実装は `matching/infrastructure/random_grouping_algorithm.py` に置く。domain types (`UserId`, `BuddyId`, `BuddyGroup`, `GroupingResult`) を使い、内部表現の `SingleAtom` / `BuddyAtom` だけ module-private で定義する。

```python
import random
from collections.abc import Mapping
from collections.abc import Sequence
from dataclasses import dataclass
from datetime import datetime
from math import ceil

from matching.domain.model.buddy_group import BuddyGroup
from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE
from matching.domain.model.group_size import TARGET_SIZE
from matching.domain.model.grouping_result import GroupingResult
from matching.domain.model.ids import BuddyId
from matching.domain.model.ids import UserId
from matching.domain.model.match_candidate import MatchCandidate


@dataclass(frozen=True, slots=True)
class _SingleAtom:
    user_id: UserId


@dataclass(frozen=True, slots=True)
class _BuddyAtom:
    buddy_id: BuddyId
    user_ids: tuple[UserId, UserId]


class RandomGroupingAlgorithm:
    def __init__(self, rng: random.Random | None = None) -> None:
        self._rng = rng if rng is not None else random.Random()

    def group(
        self,
        candidates: Mapping[UserId, MatchCandidate],
        as_of: datetime,  # noqa: ARG002
        buddy_groups: Sequence[BuddyGroup] = (),
    ) -> GroupingResult:
        return _shuffle_then_pack(list(candidates.keys()), buddy_groups, self._rng)


def _shuffle_then_pack(
    single_user_ids: list[UserId],
    buddy_groups: Sequence[BuddyGroup],
    rng: random.Random,
) -> GroupingResult:
    shuffled_singles, shuffled_buddies = _build_shuffled_atoms(
        single_user_ids, buddy_groups, rng
    )
    available_singles = len(shuffled_singles)
    available_buddies = len(shuffled_buddies)
    total_people = available_singles + 2 * available_buddies

    if total_people < MIN_SIZE:
        return _assemble_result([], [], shuffled_singles, shuffled_buddies)

    for size_plan in _build_candidate_party_size_plans(total_people):
        b_per_party = _solve_buddy_allocation(
            size_plan, available_singles, available_buddies
        )
        if b_per_party is None:
            continue
        return _assemble_result(
            size_plan, b_per_party, shuffled_singles, shuffled_buddies
        )

    return _assemble_result([], [], shuffled_singles, shuffled_buddies)


def _build_shuffled_atoms(
    single_user_ids: list[UserId],
    buddy_groups: Sequence[BuddyGroup],
    rng: random.Random,
) -> tuple[list[_SingleAtom], list[_BuddyAtom]]:
    """
    single / buddy を atom 化し、type ごとに独立 shuffle する。

    下流の _assemble_result が per-type cursor で消費するため、
    「single + buddy を 1 本にして shuffle してから type 別に切り出す」
    のと結果分布は同値。実装は独立 shuffle の方がシンプルなのでこちらを採用。
    """
    shuffled_singles = [_SingleAtom(uid) for uid in single_user_ids]
    shuffled_buddies = [_BuddyAtom(g.buddy_id, g.user_ids) for g in buddy_groups]
    rng.shuffle(shuffled_singles)
    rng.shuffle(shuffled_buddies)
    return shuffled_singles, shuffled_buddies


def _solve_buddy_allocation(
    size_plan: list[int],
    available_singles: int,
    available_buddies: int,
) -> list[int] | None:
    """
    各 party i に詰める buddy 数 b_i を決める。
    - 0 <= b_i <= s_i // 2
    - sum(b_i) <= available_buddies
    - sum(s_i - 2*b_i) <= available_singles
    feasible でなければ None。

    採用 buddy 総数 B' は B_max を採用する (= buddy をできるだけ救う)。
    """
    matched_people = sum(size_plan)
    per_party_max = [s // 2 for s in size_plan]

    b_min = max(0, ceil((matched_people - available_singles) / 2))
    b_max = min(available_buddies, sum(per_party_max))
    if b_min > b_max:
        return None

    b_total = b_max

    b_per_party = [0] * len(size_plan)
    order = sorted(range(len(size_plan)), key=lambda i: -per_party_max[i])
    remaining = b_total
    for i in order:
        take = min(per_party_max[i], remaining)
        b_per_party[i] = take
        remaining -= take
    assert remaining == 0
    return b_per_party


def _assemble_result(
    size_plan: list[int],
    b_per_party: list[int],
    shuffled_singles: list[_SingleAtom],
    shuffled_buddies: list[_BuddyAtom],
) -> GroupingResult:
    """決定した b_per_party に従って、shuffle 順を保ったまま atom を流し込む。"""
    parties: list[list[UserId]] = []
    s_cursor = 0
    b_cursor = 0
    for s_i, b_i in zip(size_plan, b_per_party, strict=True):
        party_user_ids: list[UserId] = []
        for buddy in shuffled_buddies[b_cursor : b_cursor + b_i]:
            party_user_ids.extend(buddy.user_ids)
        single_count = s_i - 2 * b_i
        for single in shuffled_singles[s_cursor : s_cursor + single_count]:
            party_user_ids.append(single.user_id)
        parties.append(party_user_ids)
        b_cursor += b_i
        s_cursor += single_count

    return GroupingResult(
        parties=parties,
        unmatched_user_ids=[a.user_id for a in shuffled_singles[s_cursor:]],
        unmatched_buddy_ids=[a.buddy_id for a in shuffled_buddies[b_cursor:]],
    )


def _build_candidate_party_size_plans(total_people: int) -> list[list[int]]:
    """
    matched_people を total_people から MIN_SIZE まで降順に走査し、
    4/5/6 の和で表せる構成を優先順位付きで列挙する。
    優先順位:
      1. matched_people が大きい
      2. size 4 party の数が多い
      3. size 5 party の数が多い
      4. size 6 party の数が少ない
    """
    candidates: list[list[int]] = []
    for matched_people in range(total_people, MIN_SIZE - 1, -1):
        plans = _enumerate_size_plans(matched_people)
        plans.sort(
            key=lambda plan: (
                -_count_size(plan, 4),
                -_count_size(plan, 5),
                _count_size(plan, 6),
            )
        )
        candidates.extend(plans)
    return candidates


def _enumerate_size_plans(matched_people: int) -> list[list[int]]:
    """4/5/6 の和で matched_people を作る (順序を区別しない) 全パターンを返す。"""
    plans: list[list[int]] = []

    def dfs(remaining: int, current: list[int], min_size: int) -> None:
        if remaining == 0:
            plans.append(list(current))
            return
        for size in (4, 5, 6):
            if size < min_size or remaining < size:
                continue
            current.append(size)
            dfs(remaining - size, current, size)
            current.pop()

    dfs(matched_people, [], MIN_SIZE)
    return plans


def _count_size(plan: list[int], size: int) -> int:
    return sum(1 for s in plan if s == size)
```

> 注: `_enumerate_size_plans` の `(4, 5, 6)` はリテラルで書く。party size の優先順位ソートも具体値 (4/5/6) に依存しているため、定数化しても可読性は上がらない。`MIN_SIZE` / `MAX_SIZE` は外部境界 (`< MIN_SIZE` で早期 return など) でだけ使う。

## ML service 変更方針

interface / application 層はすでに buddy 対応済みなので、本 plan で変更するのは **infrastructure の `RandomGroupingAlgorithm` の中身のみ**。

- `RandomGroupingAlgorithm.group(candidates, as_of, buddy_groups)` を `GroupingAlgorithm` Protocol に合わせて `GroupingResult` を返すよう更新
- 内部ロジックを `ShuffleThenPack` (本 plan の擬似コード) に置換
- `unmatched_buddy_ids` を必ず `GroupingResult` にセットする (空でも空 list)
- party size 定数は `domain/model/group_size.py` に集約 (`MIN_SIZE=4`, `TARGET_SIZE=4`, `MAX_SIZE=6`)

## 変更対象

| パス | 変更内容 |
|---|---|
| `docs/exec-plans/active/2026-04-22-buddy-random-matchmaking.md` | この計画を追加 |
| `ml/match-maker/src/matching/domain/model/group_size.py` | `MIN_SIZE=4`, `TARGET_SIZE=4`, `MAX_SIZE=6` に更新 (TARGET を新規追加) |
| `ml/match-maker/src/matching/infrastructure/random_grouping_algorithm.py` | `ShuffleThenPack` 実装 (擬似コードを正本に置換)、`GroupingResult` を返す signature に統一 |
| `ml/match-maker/src/tests/infrastructure/test_random_grouping_algorithm.py` | buddy と `4..6` 制約の単体テスト追加 |
| `ml/match-maker/src/tests/interface/test_servicer.py` | gRPC request / response の buddy ケース追加 (必要なら) |

## 実装ステップ

1. `ml/match-maker/src/matching/domain/model/group_size.py` の party size 定数を更新する
   - `MIN_SIZE=4` (現状 3)
   - `TARGET_SIZE=4` を新規追加 (現状は `random_grouping_algorithm.py` 内に直書き)
   - `MAX_SIZE=6` (変更なし)
2. `ml/match-maker/src/matching/infrastructure/random_grouping_algorithm.py` を擬似コードどおりに置換実装する
   - 入出力の型は domain 既存型を使う
     - 入力: `candidates: Mapping[UserId, MatchCandidate]`, `as_of: datetime`, `buddy_groups: Sequence[BuddyGroup]`
     - 出力: `GroupingResult`
   - 内部ヘルパー (module-private) として実装する
     - `SingleAtom` / `BuddyAtom` (内部 dataclass)
     - `build_shuffled_atoms` / `solve_buddy_allocation` / `assemble_result`
     - `build_candidate_party_size_plans` / `enumerate_size_plans` / `count_size`
   - エントリは `RandomGroupingAlgorithm.group()` メソッド。内部で `_shuffle_then_pack` (擬似コードの `shuffle_then_pack` 相当) を呼ぶ
   - `random.Random` インスタンスは `__init__` で受け取る (テストで決定論にできるよう)、デフォルトは `random.Random()`
   - 旧 `TARGET_SIZE` 直書きを削除し `domain/model/group_size.py` から import
3. `ml/match-maker/src/tests/infrastructure/test_random_grouping_algorithm.py` を更新する (テスト観点参照)
4. `ml/match-maker/src/tests/interface/test_servicer.py` を更新する (テスト観点参照)。すでに mapper / servicer が buddy 対応済みなので追加分は最小

## テスト観点

### algorithm

- 空入力で `parties=[]`, unmatched も空
- single のみで `N < 4` は全員 `unmatched_user_ids`
- single のみで `N=4,5,6,7,8,9,10,11,12` の各ケースで全 party size が `4..6` に収まり、unmatched 数が最小化される
- buddy のみで `B=2 (N=4)`, `B=3 (N=6)`, `B=5 (N=10)` などで全員 matched
  - 特に `N=10, B=5` は `[5,5]` が infeasible で priority により `[4,6]` が選ばれることを確認
- single + buddy 混在で全 buddy member が同一 party にいることを保証
- 全 party size が `4..6`
- buddy unmatched 時に `unmatched_buddy_ids` に `buddy_id` のみが入り、`unmatched_user_ids` に member user が混ざらない
- 結果の user 集合 = 入力の user 集合 (party + unmatched_user + unmatched_buddy_member の和)
- shuffle 順で先頭の buddy / single が優先採用される (rng を fix した決定論テスト)
- feasibility check の境界
  - `B_min = B_max` でちょうど成立
  - `B_min > B_max` で次 size_plan へフォールバック
- 全候補 infeasible で `parties=[]` + 全員 unmatched が返る (正常 response, 例外を投げない)

### service

- `CreateMatchesRequest(user_ids=..., buddy_groups=...)` を正しく解釈できる
- response に `unmatched_buddy_ids` が返る
- buddy unmatched 時に individual user が `unmatched_user_ids` に混ざらない

## 受け入れ条件

- random algorithm が buddy を壊さない (`assemble_result` の cursor 進行が atom 単位で行われる)
- 返却される全 party の人数が常に `4..6`
- `target=4` を基本としつつ、必要なときだけ `5`, `6` を使う
- single unmatched は `unmatched_user_ids`、buddy unmatched は `unmatched_buddy_ids` にのみ返る
- 既存 random 系テストと新規 buddy テストが green
- 計算量が `O(N³)` で抑えられる (subset 列挙や pack backtracking が存在しない)

## リスク

- buddy 数が極端に多い構成 (例: 全員 buddy で `N=10`) は `[5,5]` のような奇数 party 構成が infeasible になる。size_plan の優先順位 `(-count4, -count5, +count6)` により `[4,6]` が `[5,5]` より先に試行されるため、`B' = B_max` 方針であれば正常に成立する想定。テストで境界を網羅する
- feasibility 連続失敗時は `assemble_result([], [], ...)` で空 `parties` + 全員 unmatched を返す。これは例外ではなく正常 response で、「matched が 0」を caller 側で検知する必要がある
- generated code が最新 schema に追従していない場合、`request.buddy_groups` の参照や `unmatched_buddy_ids` のセットでエラーになる。実装着手前に generated code の状態を確認する
