# 2026-04-28 match-maker v2 (Proximity Greedy + Region) 実装計画

## 背景

- v1 (`ml/match-maker/`) は random / tag-greedy のみで、距離・拠点を考慮できない
- 本 PR で `ml/match-maker-v2/` を新設し、距離考慮 greedy アルゴリズムを実装する
- 設計の正本: `[docs/design-docs/match-maker-v2-proximity-greedy.md](/Users/s30000/Downloads/fresh26-team-k/docs/design-docs/match-maker-v2-proximity-greedy.md)`

## ゴール

- `ml/match-maker-v2/` を立ち上げ、`ProximityGreedyAlgorithm` で `RunMatchmakingUseCase` を完成させる
- backend との gRPC 契約は変更しない
- ML 側で `users.location` を SQLAlchemy 2.0 + GeoAlchemy2 で取得する
- 拠点が増えても config 編集のみで対応できる構造
- 既存 v1 と並走する (削除は別 PR)

## 非ゴール

- v1 (`ml/match-maker/`) の削除
- proto schema 変更
- backend / mobile 側変更
- タグ / 部署 / 出会い回数のスコア実装 (Protocol port のみ用意)
- 本番 docker-compose の差し替え
- alembic マイグレーション

## 確定事項

すべて design doc の「確定事項」表を参照。再掲しない。

## 主要型と命名

すべて design doc の「主要型と命名」を参照。再掲しない。命名はこの計画の正本ではなく design doc が正本。

## 実装ステップ

### Step 1: ベース skeleton

1. `ml/match-maker-v2/{AGENTS.md, Makefile, pyproject.toml, README.md}` を追加
2. 依存固定: `grpcio==1.80.0`, `protobuf==6.33.6`, `sqlalchemy==2.0.36`, `geoalchemy2==0.15.2`, `psycopg==3.2.3`, `psycopg-binary==3.2.3`, dev は v1 と同じ
3. `tool.uv.exclude-newer = "2026-04-21T00:00:00Z"` (= 7 日以上前)
4. `src/` 直下を v1 に揃える: `matching/`, `tests/`, `server.py`
5. `__init__.py` を全 package に配置

### Step 2: domain/region

1. `src/matching/domain/region/model/`:
   - `location.py`: `Location` (`distance_meters_to`, `Location.average`)
   - `region.py`: `RegionId`, `Region` (`from_anchors`, `contains`), `RegionCatalog`
2. `src/matching/domain/region/service/`:
   - `region_assignment.py`:
     - `RegionAssignment` (value)
     - `RegionAssignmentService` (Protocol)

### Step 3: domain/matching

1. `src/matching/domain/matching/model/`:
   - `ids.py`: `UserId`, `BuddyId`, `DepartmentId`, `TagId`, `Party`
   - `group_size.py`: `MIN_SIZE=4`, `TARGET_SIZE=4`, `MAX_SIZE=6`
   - `match_candidate.py`: `MatchCandidate(user_id, location, leaf_department_id?, daily_topic_tag_ids, profile_topic_tag_ids)` (`is_valid_for_scoring`)
   - `buddy_group.py`: `BuddyGroup` (v1 と同じ)
   - `grouping_result.py`: `GroupingResult` (v1 と同じ)
   - `atom.py`: `MatchAtom(user_ids, representative_location, buddy_id?)` + `from_single`, `from_buddy`, `people_count`
2. `src/matching/domain/matching/repository/`:
   - `match_candidate_repository.py`: `MatchCandidateRepository` (Protocol)
3. `src/matching/domain/matching/service/`:
   - `distance_policy.py`: `DistancePolicy` (Protocol)
   - `match_scoring_policy.py`: `MatchScoringPolicy` (Protocol、本 PR では実装空)

### Step 4: infrastructure/policy & region

1. `src/matching/infrastructure/policy/haversine_distance_policy.py`: `HaversineDistancePolicy` 実装
   (将来 `tag_affinity_scoring_policy.py` など `MatchScoringPolicy` 系もここに並べる前提)
2. `src/matching/infrastructure/region/`:
   - `catalog_region_assignment_service.py`: 圏内最近隣割当 (本番唯一の実装)
   - `default_region_catalog.py`:
     - 拠点座標定数 (Tokyo Abema/Shibuya, Osaka, Nagoya, Fukuoka, San Francisco, Guam, Ho Chi Minh)
     - `build_default_region_catalog(radius_meters: float) -> RegionCatalog` (= 外部データ集約 factory)

### Step 5: infrastructure/grouping (= ProximityGreedyAlgorithm)

1. `_pairwise_distance_matrix.py`:
   - `PairwiseDistanceMatrix` (frozen dataclass, `_matrix: tuple[tuple[float, ...], ...]`)
   - `compute(atoms, distance_policy)` classmethod
   - `distance(i, j)`, `min_distance_to_set(i, exclude_set)`
2. `_furthest_seed_picker.py`:
   - `FurthestSeedPicker.pick(available_indices, atoms, matrix) -> int`
   - 「max(min_distance to other available)」 + tie-break = index 昇順
3. `_team_grower.py`:
   - `TeamGrower.grow(seed_idx, atoms, matrix, available, target_people, max_people, min_people) -> list[int] | None`
   - complete-linkage 風: 各 step で `argmin_{i ∈ available - team} max_{j ∈ team} matrix.distance(i, j)`
   - target に到達 or `max_people` 制約で停止
   - `min_people` 未達なら `None` を返し、呼び出し側でこの seed を含めて全部 unmatched に
4. `_grouping_execution.py`:
   - `_GroupingExecution(atoms, matrix, picker, grower, min_size, target_size, max_size)`
   - `run() -> GroupingResult`
5. `proximity_greedy_algorithm.py`:
   - `ProximityGreedyAlgorithm(distance_policy)`
   - `group(candidates, as_of, buddy_groups) -> GroupingResult`
   - 内部で `MatchAtom` 化 → `_GroupingExecution.run()` を呼ぶ

### Step 6: infrastructure/repository

1. `_orm.py`:
   - `Base(DeclarativeBase)`
   - `UsersTable` (`id`, `leaf_department_id`, `location: Geography(POINT, 4326)`)
2. `postgres_match_candidate_repository.py`:
   - `__init__(session_factory: Callable[[], Session])`
   - `get_candidates(user_ids, as_of) -> Mapping[UserId, MatchCandidate]`
   - `select(UsersTable).where(UsersTable.id.in_(...))` で 1 query
   - `geoalchemy2.shape.to_shape(row.location)` → `Location(latitude=point.y, longitude=point.x)`
> 本番唯一の実装は Postgres 版のみ。テスト用 fake は production code に置かず、各テストファイル内に薄く定義する。

### Step 7: application

1. `_classified_candidates.py`:
   - `ClassifiedCandidates` (frozen dataclass)
   - `build(user_ids, buddy_groups, candidates)` classmethod
   - location NULL or invalid な user は `invalid_user_ids` に
2. `_region_split.py`:
   - `RegionSplit` (frozen dataclass)
   - `from_assignment(valid_singles, valid_buddies, assignment)` classmethod
   - 異 region buddy は `region_unmatched_buddy_ids` に
   - `ordered_region_ids()` method
3. `_matching_observer.py`:
   - `MatchingObserver(algorithm_name)` (harmony は本 PR では使わない)
   - `observe(result, classified, split, ...)`: `party_created` / `matching_completed` ログ
4. `run_matchmaking_use_case.py`:
   - `RunMatchmakingUseCase(repository, grouping, region_assignment, observer)`
   - フェーズ分割 (`_fetch_candidates`, `_assign_regions`, `_run_grouping_per_region`, `_observe`)
   - `execute(user_ids, as_of, buddy_groups) -> GroupingResult`

### Step 8: interface/grpc

1. `mapper.py`:
   - `to_buddy_groups(request) -> list[BuddyGroup]`
   - `to_response(result) -> CreateMatchesResponse`
2. `servicer.py`:
   - `MatchingServicer(use_case)`
   - `CreateMatches(request, context)` で use_case を呼ぶ
3. `server.py`:
   - 環境変数:
     - `GRPC_PORT`, `GRPC_MAX_WORKERS`
     - `MATCHMAKER_REGION_RADIUS_METERS` (本番値)
     - `DATABASE_URL` (psycopg URI)
   - SQLAlchemy engine + Session factory を組み立て、repository に注入

### Step 9: tests

1. `tests/domain/region/`:
   - `test_location.py` (距離 / 平均)
   - `test_region.py` (contains / from_anchors)
   - `test_region_assignment.py` (Catalog)
2. `tests/domain/matching/`:
   - `test_match_atom.py` (single/buddy 構築 / people_count)
3. `tests/infrastructure/grouping/`:
   - `test_pairwise_distance_matrix.py`
   - `test_furthest_seed_picker.py`
   - `test_team_grower.py`
   - `test_proximity_greedy_algorithm.py` (基本ケース)
   - `test_proximity_greedy_property.py` (hypothesis: 不変条件 1〜4)
4. `tests/infrastructure/repository/`:
   - `test_postgres_match_candidate_repository.py` (mock session ベース)
5. `tests/application/`:
   - `test_run_matchmaking_use_case.py` (フェーズ分割の検証)
   - `test_region_split.py`
6. `tests/interface/`:
   - `test_servicer.py`
   - `test_mapper.py`
7. `tests/e2e/`:
   - `test_e2e_invariants.py` (gRPC 経由)
8. `tests/golden/test_proximity_greedy_golden.py`:
   - SynthUser 生成 → 拠点に振り分け → 結果スナップショット

### Step 10: 仕上げ

1. `make lint` / `make test` を v2 に対して通す
2. `README.md` に v2 の使い方を簡潔に書く
3. `docs/design-docs/index.md` に v2 design doc へのリンクを追加
4. `docs/exec-plans/active/README.md` (もしあれば) に本 plan を追加 (= リンクのみ)

## テスト観点 (受け入れ条件相当)

### domain

- `Location.distance_meters_to`: 既知 2 点で誤差 < 1%
- `Location.average`: 入力 0 個で `ValueError`
- `Region.from_anchors`: anchor 0 個で `ValueError` (= `Location.average` 経由)
- `Region.contains`: 半径ちょうどで `True`
- `RegionAssignmentService`: NULL location → unassigned, 圏外 → unassigned, 同距離 → `RegionId.value` 昇順

### algorithm

- 全員同位置 で party 1 つ
- 2 群クラスター で party 2 つ
- buddy 含む party (buddy 不可分)
- buddy 異 region → `unmatched_buddy_ids`
- N < MIN_SIZE → 全員 unmatched
- target を超えても MAX を超えない
- 1 chain で MIN 未達 → その chain 全部 unmatched

### property

1. **同 region 内チームの平均ペア距離 ≤ region 全体の平均ペア距離** (アルゴリズムの主要動機)
2. party サイズ ∈ [4, 6]
3. 入力 user 集合 = 出力 user 集合 (= party + unmatched)
4. buddy 不可分

### golden

- 決定論 RNG で SynthUser を 100 / 500 / 1000 人生成し拠点に振り分け
- 出力 (parties / unmatched) を JSON snapshot し、変更時に diff が見える

### repository

- `PostgresMatchCandidateRepository` の SQL 構築・shapely 変換を mock session で検証

### e2e

- `CreateMatchesRequest(user_ids=[...])` → `CreateMatchesResponse` で party / unmatched が返る
- `unmatched_buddy_ids` が空 list で返る (buddy なしのケース)

## 受け入れ条件

- `make lint` (= `ruff check src/`) clean
- `make test` (= 全テスト) green
- design doc の「確定事項」がすべて実装されている
- `docs/design-docs/index.md` が更新されている
- `ml/match-maker/` (v1) は変更されていない (= 並走)
- 拠点追加 (例: 仙台) が `default_region_catalog.py` の編集 ≤ 10 行で済む

## リスク

- SQLAlchemy / GeoAlchemy2 を ML に新規導入 → 依存解決の lock ファイル sync が必要
- `psycopg-binary` が ARM macOS で動作するか → 公式 wheel あり、要確認
- chain 成長は近似で最適解ではない → property / golden で受容性確認
- CI 時間 ≒ 2 倍 → workflow を v1 / v2 別 job 化することで解消可能 (本 PR では分けない)

## 進め方

- 単一 PR で全部入れる (Step 1 → Step 10)
- size が大きいので **commit はサブタスク (Step) ごとに分ける** ことで review しやすくする
- 各 commit で `make lint` / `make test` が通る状態を維持

## 関連リンク

- 設計の正本: `[docs/design-docs/match-maker-v2-proximity-greedy.md](/Users/s30000/Downloads/fresh26-team-k/docs/design-docs/match-maker-v2-proximity-greedy.md)`
- 参考 v1: `[ml/match-maker/](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/)`
- 参考 buddy ロジック: `[docs/exec-plans/active/2026-04-22-buddy-random-matchmaking.md](/Users/s30000/Downloads/fresh26-team-k/docs/exec-plans/active/2026-04-22-buddy-random-matchmaking.md)`
- 参考 SynthUser 生成: `[ml/match-maker/scripts/eval/generate_and_evaluate.py](/Users/s30000/Downloads/fresh26-team-k/ml/match-maker/scripts/eval/generate_and_evaluate.py)`
