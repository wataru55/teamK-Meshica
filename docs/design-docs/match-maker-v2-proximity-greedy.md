# match-maker v2: 距離 / 拠点を考慮した Proximity Greedy マッチメイキング

## 背景

- 既存 `ml/match-maker/` (v1) は random / tag-greedy のみで、**地理的近接性** および **拠点 (region)** を考慮できない
- 異なる支社のユーザー同士がマッチされてしまう
- 将来的にタグ・部署・出会い回数などのスコアを足したいが、v1 はモジュール構造が layer-first 1 階層で、サブドメイン分割されておらず、スコア合算ポイントの拡張点が分散している
- 関連既存資産:
  - `[ml/match-maker/](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/)` (v1, 距離未対応)
  - `[wiki/ERD.md](/Users/s30000/Downloads/fresh26-team-k/wiki/ERD.md)` の `users.location` (PostGIS `geography(Point, 4326)`)

## ゴール

1. **距離・拠点を考慮した greedy** で組まれる新サービス `ml/match-maker-v2/` を立ち上げる
2. backend との gRPC 契約 (`internal/matchmaking/v1/MatchmakingService.CreateMatches`) は**完全に維持**
3. ML 側が `users.location` を **直接 DB から取得** する (proto 経由ではない)
4. アルゴリズムは **Proximity Greedy** (= 各 region 内で「最も孤立したユーザー」を seed に、近い順にチームを成長させる)
5. **拠点が増えても config 変更だけで対応** できる構造
6. 将来のタグ / 部署 / 出会い回数スコアの拡張点 (`MatchScoringPolicy`) を Protocol port として用意 (実装は今 PR では距離のみ)

## 非ゴール

- v1 (`ml/match-maker/`) の削除 (本 PR では並走、削除は別 PR で行う)
- proto schema の変更
- backend 側の変更
- mobile 側の変更
- タグ / 部署 / 出会い回数の実スコア実装
- region の動的編集 UI (config ファイル更新で対応)

## 確定事項

| 項目 | 決定 |
|---|---|
| パッケージ位置 | `ml/match-maker-v2/` (v1 と並走) |
| ディレクトリ構造 | サブドメイン分割 (hybrid): `domain/{matching,region}/...` + flat `application/`, `infrastructure/`, `interface/` |
| アルゴリズム名 | `ProximityGreedyAlgorithm` |
| seed 戦略 | **`max(min_distance)`**: 「最近隣までの距離が最も大きい atom」 = 最も孤立した atom |
| chain 成長戦略 | seed の最近傍から順に詰める |
| party size | v1 と同じ `MIN_SIZE=4`, `TARGET_SIZE=4`, `MAX_SIZE=6` |
| region 定義 | v1 と同じ「拠点中心 + 半径」円。半径は `radius_meters` 必須引数 (domain にデフォルト持たせない) |
| 東京 region 中心 | Abema Towers + 渋谷スクランブルスクエア の **算術平均** |
| location NULL の扱い | 常に unmatched (= region 割当不可) |
| region 圏外 | unmatched |
| buddy: 異 region | unmatched (`unmatched_buddy_ids` へ) |
| buddy の距離計算 | **緯度経度の中点** を atom 代表座標とする 1 atom (weight フィールドは持たず、`len(user_ids)` で人数判定) |
| DB 接続 | **SQLAlchemy 2.0 + GeoAlchemy2** (新規依存) |
| proto | 変更なし (`user_ids[]`, `buddy_groups[]`) |
| v1 廃止 | 別 PR (本 PR では `ml/match-maker-v2/` 追加のみ) |

## ディレクトリ構造

```
ml/match-maker-v2/
├── AGENTS.md                       # v1 ルール継承 + v2 追記
├── Makefile                        # v1 と同形 (ただし grouping default は proximity-greedy)
├── pyproject.toml                  # SQLAlchemy / GeoAlchemy2 / psycopg 追加
├── README.md
└── src/
    ├── matching/
    │   ├── domain/
    │   │   ├── matching/
    │   │   │   ├── model/          # MatchCandidate, BuddyGroup, GroupingResult, ids, group_size, MatchAtom
    │   │   │   ├── repository/     # MatchCandidateRepository (Protocol)
    │   │   │   └── service/        # MatchScoringPolicy (Protocol), DistancePolicy (Protocol)
    │   │   └── region/
    │   │       ├── model/          # Location, Region, RegionId, RegionCatalog
    │   │       └── service/        # RegionAssignmentService (Protocol), RegionAssignment (value)
    │   ├── application/
    │   │   ├── run_matchmaking_use_case.py
    │   │   ├── _classified_candidates.py
    │   │   ├── _region_split.py
    │   │   └── _matching_observer.py
    │   ├── infrastructure/
    │   │   ├── grouping/
    │   │   │   ├── proximity_greedy_algorithm.py
    │   │   │   ├── _pairwise_distance_matrix.py
    │   │   │   ├── _furthest_seed_picker.py
    │   │   │   ├── _team_grower.py
    │   │   │   └── _grouping_execution.py
    │   │   ├── region/
    │   │   │   ├── catalog_region_assignment_service.py
    │   │   │   └── default_region_catalog.py
    │   │   ├── repository/
    │   │   │   ├── postgres_match_candidate_repository.py    # SQLAlchemy + GeoAlchemy2 (本番唯一の実装)
    │   │   │   └── _orm.py                                    # SQLAlchemy table 定義
    │   │   └── policy/                                        # *Policy port の具象実装の集約先
    │   │       └── haversine_distance_policy.py
    │   │       # 将来: tag_affinity_scoring_policy.py
    │   │       # 将来: department_diversity_scoring_policy.py
    │   │       # 将来: encounter_freshness_scoring_policy.py
    │   │       # 将来: composite_match_scoring_policy.py
    │   └── interface/
    │       └── grpc/
    │           ├── servicer.py
    │           └── mapper.py
    ├── server.py
    └── tests/
        ├── domain/
        │   ├── matching/
        │   │   └── ... (各 model / service の unit)
        │   └── region/
        │       └── ...
        ├── application/
        ├── infrastructure/
        │   ├── grouping/
        │   │   ├── test_proximity_greedy_algorithm.py
        │   │   └── test_proximity_greedy_property.py     # 平均距離不変条件
        │   ├── repository/
        │   └── region/
        ├── interface/
        ├── e2e/
        └── golden/
            └── test_proximity_greedy_golden.py            # SynthUser ベース
```

## 主要型と命名

### domain/matching/model

| 型 | 役割 | 主要 method |
|---|---|---|
| `UserId`, `BuddyId`, `DepartmentId`, `TagId`, `Party` | v1 と同じ ID/Party | `Party.from_user_ids` |
| `MatchCandidate` | 候補 user. `user_id, location, leaf_department_id?, daily_topic_tag_ids?, profile_topic_tag_ids?, encounters_by_peer?` | `is_valid_for_scoring` (location が NULL でないこと) |
| `BuddyGroup` | 2 人組 | (v1 と同じ) |
| `GroupingResult` | `parties, unmatched_user_ids, unmatched_buddy_ids` | (v1 と同じ) |
| `group_size` constants | `MIN_SIZE=4, TARGET_SIZE=4, MAX_SIZE=6` | — |
| `MatchAtom` | single または buddy を統合した atom. `user_ids, representative_location, buddy_id?` | `from_single`, `from_buddy`, `people_count` (= `len(user_ids)`) |

### domain/matching/repository

| 型 | 役割 |
|---|---|
| `MatchCandidateRepository` (Protocol) | `get_candidates(user_ids, as_of) -> Mapping[UserId, MatchCandidate]` |

### domain/matching/service

| 型 | 役割 |
|---|---|
| `DistancePolicy` (Protocol) | `distance(a: Location, b: Location) -> float` (将来 Manhattan 等差し替え可能) |
| `MatchScoringPolicy` (Protocol) | `score(team: Sequence[MatchCandidate], distance_policy) -> float` (将来用、本 PR では実装空) |

### domain/region/model

| 型 | 役割 | 主要 method |
|---|---|---|
| `Location` | `latitude, longitude` | `distance_meters_to`, `Location.average` |
| `RegionId` | `value: str` | — |
| `Region` | `region_id, center, radius_meters` | `contains`, `from_anchors` |
| `RegionCatalog` | `regions: list[Region]` | (iteration) |

### domain/region/service

| 型 | 役割 |
|---|---|
| `RegionAssignmentService` (Protocol) | `assign(candidates) -> RegionAssignment` |
| `RegionAssignment` (value) | `assignments: Mapping[UserId, RegionId], unassigned_user_ids: list[UserId]` |

### infrastructure/region

| 型 | 役割 |
|---|---|
| `CatalogRegionAssignmentService` | カタログ最近隣割当 (本番) |
| `default_region_catalog.py` の `build_default_region_catalog(radius_meters)` | 拠点座標定数 + Catalog 構築 (外部データソースを集約する factory なので module-level 関数で OK) |

### infrastructure/grouping

| 型 | 役割 | 主要 method |
|---|---|---|
| `ProximityGreedyAlgorithm` (= `GroupingAlgorithm` 実装) | エントリ。region 内 1 回分の grouping を実行 | `group(candidates, as_of, buddy_groups) -> GroupingResult` |
| `PartySizePlanner` | 総人数 N から party size 列を事前計画 (例: N=9 → [4, 5]) | `plan(total_people) -> list[int]` |
| `PairwiseDistanceMatrix` | atom 間距離キャッシュ (value object, immutable) | `distance(i, j)`, `min_distance_to_set(i, set)`, `max_distance_to_set(i, set)` |
| `FurthestSeedPicker` | "max(min_distance)" で seed を選ぶ class | `pick(available_indices, matrix) -> int` |
| `TeamGrower` | seed から target_people 人になるまで chain を成長 (per-call で target を受ける) | `grow(seed_idx, target_people, atoms, matrix, available) -> list[int]` |
| `_GroupingExecution` | 1 回分の実行状態を持つ private executor。size_plan を順番に消化 | `run() -> GroupingResult` |

### infrastructure/policy

`*Policy` Protocol の具象実装を一括して置く層。本 PR は `HaversineDistancePolicy` のみだが、
将来は `MatchScoringPolicy` 系 (タグ親和度・部署多様性・出会い頻度) もここに並べる。
分散しないことで「ある policy port の実装はどこを見ればいいか」が一目で分かる。

| 型 | 役割 |
|---|---|
| `HaversineDistancePolicy` (= `DistancePolicy` 実装) | Haversine 距離 (= `Location.distance_meters_to`) を返す |
| (将来) `TagAffinityScoringPolicy` | タグ親和度 |
| (将来) `DepartmentDiversityScoringPolicy` | 部署多様性 |
| (将来) `EncounterFreshnessScoringPolicy` | 出会い回数 |
| (将来) `CompositeMatchScoringPolicy` | 上記を重み付き合算 |

### infrastructure/repository

| 型 | 役割 |
|---|---|
| `PostgresMatchCandidateRepository` | SQLAlchemy 2.0 + GeoAlchemy2 で `users` テーブルから `user_id, leaf_department_id?, location` を取得。**本番唯一の実装**。 |
| `_orm.py` | SQLAlchemy `MappedAsDataclass` での table 定義 (`UsersTable.location: Mapped[WKBElement]`) |

> テスト用の repository fake は port を共有する形で各テストファイル内に定義する (例: `_FakeMatchCandidateRepository`)。production code には置かない。

### application

| 型 | 役割 |
|---|---|
| `RunMatchmakingUseCase` | エントリ |
| `ClassifiedCandidates` | valid / invalid 候補の分類 (v1 と同形) |
| `RegionSplit` | region ごとの single / buddy / unmatched 分割結果。`from_assignment` で構築 |
| `MatchingObserver` | 構造化ログ (party_created, matching_completed) |

## アルゴリズム詳細

### 全体フロー

```
RunMatchmakingUseCase.execute(user_ids, as_of, buddy_groups):
  1. candidates  = MatchCandidateRepository.get_candidates(...)        # SQLAlchemy で 1 query
  2. classified  = ClassifiedCandidates.build(...)                     # location NULL は invalid に
  3. assignment  = RegionAssignmentService.assign(classified.valid)    # user_id -> region_id
  4. split       = RegionSplit.from_assignment(classified, assignment) # buddy 異 region は unmatched
  5. outcome     = run_grouping_per_region(split, as_of)
  6. result      = build_final_result(classified, split, outcome)
  7. observer.observe(result, ...)
  return result
```

### 1 region 内の Proximity Greedy

```
ProximityGreedyAlgorithm.group(region_candidates, as_of, region_buddies):
  atoms       = [MatchAtom.from_single(c) for c in region_candidates]
                + [MatchAtom.from_buddy(bg, candidates) for bg in region_buddies]
  total_people = sum(atom.people_count for atom in atoms)
  size_plan   = PartySizePlanner.plan(total_people)        # 事前計画 (例: N=9 -> [4,5])
  if not size_plan: return all_unmatched(atoms)

  matrix      = PairwiseDistanceMatrix.compute(atoms, distance_policy)
  available   = set(range(len(atoms)))
  parties     = []
  for target_size in size_plan:
    if not available: break
    seed     = FurthestSeedPicker.pick(available, matrix)
    team     = TeamGrower.grow(
                  seed_idx=seed,
                  target_people=target_size,
                  atoms=atoms,
                  matrix=matrix,
                  available=available,
              )
    if team is None: break       # buddy 制約等で組めない場合は残りを unmatched に
    parties.append(party_from(team))
    available -= set(team)

  return GroupingResult(
    parties=parties,
    unmatched_user_ids=[uid for atom in remaining_singles(available)],
    unmatched_buddy_ids=[atom.buddy_id for atom in remaining_buddies(available)],
  )
```

### `FurthestSeedPicker` の "最も孤立した" 定義

各 atom `a` について、**他の available atom までの最小距離** `m(a) = min_{b ≠ a, b ∈ available} matrix.distance(a, b)` を計算し、
`argmax_a m(a)` を seed とする。`available` が 1 個なら `m = ∞` 扱い (= 必ず seed)。tie-break は atom の index 昇順 (= input order の決定的順序)。

意味: 「最近隣までも遠い」ユーザー = 最も取り残されやすいユーザーから先に救う。

### `PartySizePlanner` の優先順位 (= leftover 最小化)

総人数 `N` から、各 party のサイズを事前に決める。優先順位:

1. **matched_people 最大** (= unmatched を最小化)
2. size 4 の party 数が多い (= TARGET_SIZE 寄り)
3. size 5 の party 数が多い
4. size 6 の party 数が少ない (= 大きい party を作りすぎない)

例:

| N | plan | 備考 |
|---|---|---|
| 4 | [4] | |
| 7 | [6] | matched=6 が matched=4 より上位 (1 unmatched) |
| 8 | [4, 4] | |
| 9 | [4, 5] | (4, 4) + 1 unmatched より優先 |
| 10 | [4, 6] | (5, 5) より priority 上位 |
| 11 | [5, 6] | |
| 12 | [4, 4, 4] | |
| 13 | [4, 4, 5] | |
| 14 | [4, 4, 6] | |

これにより N=9 などの「中途半端な人数」でも leftover を 1 人未満に抑えられる。

### `TeamGrower` の chain 成長 (per-call target)

`PartySizePlanner` から渡される `target_people` ごとに 1 chain を組む。

1. `team = [seed]`, `current_people = atoms[seed].people_count`
2. while `current_people < target_people`:
   - 第 1 候補: `argmin_{i ∈ available - team, current_people + atoms[i].people_count ≤ target_people} max_{j ∈ team} matrix.distance(i, j)`
     (= target ぴったりに収まり、かつ team 全員から近い atom)
   - 第 1 候補が無ければ第 2 候補: 同条件で `≤ MAX_SIZE` (= buddy で target ぴったり不可なときの吸収許容)
   - どちらも無ければ break
3. もし `current_people < MIN_SIZE` ならこの chain は失敗 (None)。`_GroupingExecution` 側で残り atom を unmatched に戻す
4. return team

`argmin max distance` は **complete-linkage 風** の貪欲 (= "team 全体から見て最も離れている人を入れない")。これにより chain がまばらに広がるのを防ぐ。

### buddy の扱い

- `MatchAtom.from_buddy(group, candidates)`: `representative_location = Location.average([candidates[u1].location, candidates[u2].location])`, `user_ids = (u1, u2)`, `buddy_id = group.buddy_id`
- `people_count = len(user_ids) = 2`
- 異 region buddy は `RegionSplit.from_assignment` の段階で `unmatched_buddy_ids` に振り分け。本アルゴリズムまで到達しない

### NULL location

- `ClassifiedCandidates.build` で `MatchCandidate.is_valid_for_scoring` が False のものは `invalid_user_ids` へ
- `MatchCandidate.is_valid_for_scoring` の v2 定義: `location is not None` (department 等は将来用フィールドで本 PR では non-required)
- 結果として `unmatched_user_ids` に必ず入る

### 計算量

| 段階 | オーダ |
|---|---|
| atom 化 | `O(N)` |
| `PartySizePlanner.plan` | `O(N²)` (DFS で {4,5,6} 分解の列挙、サイズは小さい) |
| 距離行列計算 | `O(N²)` |
| seed 選び (k 回) | `O(k · N)` |
| chain 成長 (1 chain あたり target_size 回) | `O(target_size · N)` |
| 全 chain | `O((N / target_size) · target_size · N) = O(N²)` |
| **全体 / 1 region** | **`O(N²)`** |

region 数を `R` とすると、各 region 内で完全独立処理なので最悪 `O(Σ N_r²) ≤ O(N²)`。
`N=1024` (拠点 max 規模) で `~10^6` 距離計算 = ms オーダ。

## SQLAlchemy + GeoAlchemy2 設計

### 依存

```toml
dependencies = [
    "grpcio==1.80.0",
    "protobuf==6.33.6",
    "sqlalchemy==2.0.36",
    "geoalchemy2==0.15.2",
    "psycopg==3.2.3",
    "psycopg-binary==3.2.3",
]
```

### ORM 表

`infrastructure/repository/_orm.py`:

```python
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column
from geoalchemy2 import Geography
from geoalchemy2.shape import to_shape

class Base(DeclarativeBase):
    pass

class UsersTable(Base):
    __tablename__ = "users"
    id: Mapped[str] = mapped_column(primary_key=True)
    leaf_department_id: Mapped[str | None]
    location: Mapped[WKBElement | None] = mapped_column(
        Geography(geometry_type="POINT", srid=4326)
    )
```

### 変換

`PostgresMatchCandidateRepository.get_candidates(user_ids, as_of)`:

1. `select(UsersTable).where(UsersTable.id.in_([uid.value for uid in user_ids]))`
2. 結果の `UsersTable.location` を `geoalchemy2.shape.to_shape(...)` で `shapely.geometry.Point` に変換
3. `Location(latitude=point.y, longitude=point.x)` に変換 (PostGIS は `(longitude, latitude)` 順)
4. `MatchCandidate(user_id, leaf_department_id, location, ...)` を構築

### 接続

- `create_engine(database_url, pool_pre_ping=True, pool_size=5, max_overflow=10)` を `server.py` で構築
- `Session` factory を repository に inject
- AS_OF (時刻) は本 PR では未使用 (将来 encounters の `since as_of` フィルタに使う)

### benefits 説明

| 項目 | raw psycopg | SQLAlchemy + GeoAlchemy2 |
|---|---|---|
| GEOGRAPHY 列の型変換 | 自前で `ST_X / ST_Y` を SELECT に書く | `Geography` 型が WKB → shapely を自動変換 |
| クエリの変更耐性 | 文字列 SQL 編集 | 型付き query expression |
| connection / pool | 自前 | engine + Session 標準 |
| マイグレーション | (なし) | (将来 alembic と接続可能) |
| テスト容易性 | Cursor 抽象化が必要 | Session を mock or in-memory SQLite (PostGIS 抜き) |

## テスト戦略

### unit (`tests/domain/`)

- `Location.distance_meters_to`: 既知の 2 点 (東京-大阪 ≈ 400km) で誤差 < 1%
- `Location.average`: 2 点・3 点の算術平均
- `Region.contains`: 半径境界
- `Region.from_anchors`: 平均座標
- `RegionAssignmentService` 各実装: NULL location, 圏外, tie-break

### unit (`tests/infrastructure/grouping/`)

- `PairwiseDistanceMatrix`: 対称性、`distance(i, i) = 0`
- `FurthestSeedPicker`: 1 個・2 個・3 個 atom
- `TeamGrower`: target に到達, MAX 超えで停止, MIN 未達で fail
- `ProximityGreedyAlgorithm`:
  - 全員同位置 → どの組み合わせでも有効 party
  - 2 クラスター (region 内に 2 つ群) → 群ごとに party
  - buddy 含む → buddy 不可分
  - location NULL → unmatched (但しこれは use_case 側で弾かれるはず、念のため)

### property (`tests/infrastructure/grouping/test_proximity_greedy_property.py`)

`hypothesis` で:

1. **不変条件 1**: 「同 region 内チームの平均ペア距離 ≤ region 全体の平均ペア距離」
2. **不変条件 2**: party サイズ ∈ [4, 6]
3. **不変条件 3**: party + unmatched の user 集合 = 入力 user 集合
4. **不変条件 4**: buddy 不可分 (= party に buddy member 1 人だけ入っていない)

### golden (`tests/golden/test_proximity_greedy_golden.py`)

- `[ml/match-maker/scripts/eval/generate_and_evaluate.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/scripts/eval/generate_and_evaluate.py)` の `SynthUser` 生成ロジックを **真似て** v2 に再現 (v1 を直接 import せず)
- 東京 / 大阪 / 福岡 等に振り分けて grouping を実行し、決定論 RNG で結果スナップショット
- snapshot 不一致時はテスト fail

### e2e (`tests/e2e/`)

- gRPC 経由 で `CreateMatchesRequest` → `CreateMatchesResponse`
- 各テストに薄い `_FakeMatchCandidateRepository` を定義して使う (実 DB は接続できない CI を想定)

### repository (`tests/infrastructure/repository/`)

- `PostgresMatchCandidateRepository` の SQL 構築・shapely 変換を、SQLAlchemy 公式の `MockConnection` または in-memory SQLite (GeoAlchemy2 は SpatiaLite で限定的にしか動かないため、Postgres 実機テストは別途 docker compose で用意) で検証
- 本 PR では **MockConnection ベースの unit test 中心**、実機テストは fixture 整備を別 PR

## fallback と運用

- `users.location IS NULL` のユーザー: 必ず `unmatched_user_ids` に入る (例外を投げない)
- region 全圏外のユーザー: 同上
- `total_people < MIN_SIZE` の region: その region の atom は全部 unmatched
- DB 接続失敗: gRPC INTERNAL を返し、`matching_completed` log は出さない (= use_case まで到達しない)
- proto 変更時: 本 PR スコープ外。proto を変えるときは backend と同調必要

## マイグレーション計画 (v1 → v2)

| Phase | 内容 | この PR |
|---|---|---|
| 1 | `ml/match-maker-v2/` 追加。CI ワークフロー追加 | ✅ |
| 2 | docker-compose の `matchmaker` を v2 に切替 (運用判断) | ❌ 別 PR |
| 3 | v1 の eval スクリプト・ドキュメントを v2 に移植 | ❌ 別 PR |
| 4 | v1 (`ml/match-maker/`) を削除 | ❌ 別 PR |

本 PR は **追加だけ**で、本番影響はゼロ。

## 拠点拡張シナリオ

「拠点 (例: 仙台) を追加」する想定:

1. `infrastructure/region/default_region_catalog.py` に `SENDAI_ANCHOR = Location(...)` を追加
2. `build_default_region_catalog(...)` の `regions` リストに `Region(region_id=RegionId("sendai"), center=SENDAI_ANCHOR, radius_meters=...)` を追加
3. (DB 側 `users.location` はそのまま、新拠点付近のユーザーが自動的に sendai region に割り当たる)

**コード変更行数: 1 ファイル, ≤ 10 行**。アルゴリズム本体・use_case・テストの大半に変更なし。

## リスク

- SQLAlchemy / GeoAlchemy2 を ML に新規導入 → 学習コストおよび lock ファイル sync 必要
- `psycopg-binary` の precompiled wheel が macOS arm64 に対応していることを確認済 (公式 wheel あり)
- region 半径の妥当値 (15km?) は本 PR では `radius_meters` を必須引数化して config 経由で設定。本番値は別途決定
- chain 成長の "complete-linkage 風" は最適解ではない (= NP-hard なので近似)。golden / property test で受容可能性を担保
- 既存 v1 と並走するため、CI 時間が約 2 倍に増える可能性

## 関連リンク

- `[wiki/ERD.md](/Users/s30000/Downloads/fresh26-team-k/wiki/ERD.md)`: `users.location` の型
- `[ml/match-maker/AGENTS.md](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/AGENTS.md)`: ML 領域の class-first ルール
- `[docs/exec-plans/active/2026-04-22-buddy-random-matchmaking.md](/Users/s30000/Downloads/fresh26-team-k/docs/exec-plans/active/2026-04-22-buddy-random-matchmaking.md)`: buddy 関連の設計の正本
- `[ml/match-maker/scripts/eval/generate_and_evaluate.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/scripts/eval/generate_and_evaluate.py)`: golden test の参考
