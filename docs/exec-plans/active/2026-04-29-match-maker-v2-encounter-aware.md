# 2026-04-29 match-maker-v2 Encounter-Aware Distance Policy 実装計画

- 設計の正本: [docs/design-docs/match-maker-v2-encounter-aware.md](/Users/s30000/Downloads/fresh26-team-k/docs/design-docs/match-maker-v2-encounter-aware.md)
- 前提実装: [docs/design-docs/match-maker-v2-proximity-greedy.md](/Users/s30000/Downloads/fresh26-team-k/docs/design-docs/match-maker-v2-proximity-greedy.md)

## 目的

- 「最近会った人ほど距離が遠く感じる」乗算式 (`eff = haversine × (1 + α · encounter_decay)`) を v2 に実装する
- 東京二オフィス (CA本社 / AbemaTowers, 約 1km) で同オフィス出社者だけが繰り返しマッチする「内部シャッフル」を抑制する
- α=3 を初期値として採用 (要因分析は design doc §6)

## 対象範囲

- `ml/match-maker-v2/` 配下のみ。`ml/match-maker/` (v1) は触らない
- `docs/design-docs/` と `docs/exec-plans/active/` への文書追加
- `ml/match-maker-v2/eval/` (gitignore 対象) に α=3 可視化スクリプトを追加

## スコープ外

- v1 (`ml/match-maker/`) の変更
- proto / backend / mobile 変更
- タグ / 部署 / 年齢などの他スコア追加 (別 PR)
- alembic 等のマイグレーション (PARTY_MEMBERSHIP は既存)
- 本番 docker-compose 差し替え

## 前提

- 既に v2 が PR-ready で動作している
- backend seed (`make seed/up`) 投入済み (or 任意のテストデータ)
- PostGIS が docker-compose の `postgis/postgis:16-3.4-alpine` で立ち上がっている
- `DATABASE_URL` 経由で SQLAlchemy 2.0 + GeoAlchemy2 で接続できる

## issue 対応範囲

- 親 issue: (TBD - 起票時に追記)
- 本 PR で完結: encounter 機能フル実装 + 評価スクリプト + テスト
- 後続 PR (任意): タグ / 部署スコア、`MatchScoringPolicy` (team-level)

## 実施ステップ

### Step 1: 文書

1. design doc `docs/design-docs/match-maker-v2-encounter-aware.md` 起票 (本ファイルの相方)
2. 本 exec plan を `docs/exec-plans/active/` に追加

### Step 2: 評価フォルダ + α=3 可視化

1. `ml/match-maker-v2/eval/` を新設
2. `.gitignore` に `eval/` を追加 (生成画像と script はローカルのみ)
3. `eval/plot_alpha_sensitivity.py` を作成
  - matplotlib + numpy で以下を描画:
    - heatmap: `effective_distance(haversine, encounter_decay)` (α=3 固定)
    - line plot: 固定 haversine (100m, 500m, 1km, 3km, 5km) ごとの effective vs encounter_decay
    - crossover plot: 「同オフィス 100m × N 回」と「異オフィス 1km × 0 回」の effective を重ねる
4. `eval/README.md` (ローカル用、gitignore 内) で実行手順を記録
5. 実行コマンド: `cd ml/match-maker-v2/eval && uv run python plot_alpha_sensitivity.py`

### Step 3: domain/encounter

1. `src/matching/domain/encounter/__init__.py`
2. `src/matching/domain/encounter/model/__init__.py`
3. `src/matching/domain/encounter/model/past_encounter.py`:
  - `PastEncounter(peer: UserId, occurred_at: datetime)` (frozen dataclass, slots=True)
  - `__post_init_`_ で `occurred_at` の tz-aware 確認

### Step 4: domain/matching の修正

1. `src/matching/domain/matching/service/encounter_policy.py` (NEW):
  - `EncounterPolicy` (Protocol):
    - `weight(encounters: Sequence[PastEncounter], as_of: datetime) -> float`
2. `src/matching/domain/matching/service/distance_policy.py` (MODIFY):
  - 引数 `Location` → `MatchAtom`
3. `src/matching/domain/matching/model/match_candidate.py` (MODIFY):
  - `encounters_by_peer: Mapping[UserId, int]` を **削除**
  - `encounters_with: Mapping[UserId, tuple[datetime, ...]]` を追加 (default `field(default_factory=dict)`)

### Step 5: infrastructure/policy

1. `src/matching/infrastructure/policy/exponential_decay_encounter_policy.py` (NEW):
  - `ExponentialDecayEncounterPolicy(decay_days: float = 90.0, window_days: float = 365.0)`
  - `weight(encounters, as_of) -> float`
2. `src/matching/infrastructure/policy/encounter_aware_distance_policy.py` (NEW):
  - `EncounterAwareDistancePolicy(base, encounter_policy, alpha, candidates, as_of)`
  - `distance_meters(a: MatchAtom, b: MatchAtom) -> float`
  - 中身: `base × (1 + α × avg_encounter_weight)`
3. `src/matching/infrastructure/policy/haversine_distance_policy.py` (MODIFY):
  - シグネチャを `MatchAtom` ベースに更新

### Step 6: infrastructure/grouping (シグネチャ追従)

1. `src/matching/infrastructure/grouping/_pairwise_distance_matrix.py`:
  - `distance_policy.distance_meters(atoms[i], atoms[j])` に書き換え (Location 取り出しを policy 内部に移動)

### Step 7: infrastructure/repository (encounter JOIN)

1. `src/matching/infrastructure/repository/_orm.py`:
  - `PartyMembershipsTable`, `PartiesTable` を追加 (status / created_at)
2. `src/matching/infrastructure/repository/postgres_match_candidate_repository.py`:
  - `find_in_regions` 内で region 確定 user 群について encounter SQL を 1 回追加で実行
  - 結果を `Mapping[UserId, dict[UserId, list[datetime]]]` に集約
  - `MatchCandidate.encounters_with` を埋めて返す

### Step 8: server.py の DI 配線

1. 環境変数 `MATCHMAKER_ENCOUNTER_ALPHA` (default `3.0`) を追加
2. 環境変数 `MATCHMAKER_ENCOUNTER_DECAY_DAYS` (default `90.0`)
3. 環境変数 `MATCHMAKER_ENCOUNTER_WINDOW_DAYS` (default `365.0`)
4. `build_servicer` で:
  - `ExponentialDecayEncounterPolicy(decay_days, window_days)` 作成
  - `HaversineDistancePolicy()` を base として持ち、`EncounterAwareDistancePolicy(base, enc_policy, alpha, candidates, as_of)` を group ごとに注入する仕組みに変更
5. `Makefile` に同 3 変数を追加 (default 値)
6. `README.md` の env vars 表に追加

### Step 9: tests

1. `tests/domain/encounter/test_past_encounter.py`
2. `tests/infrastructure/policy/test_exponential_decay_encounter_policy.py`:
  - 0 件 → 0
  - 今日 1 件 → 1.0
  - 90 日前 1 件 → ≈ 0.368
  - 366 日前 1 件 → 0
  - 複数件の和
3. `tests/infrastructure/policy/test_encounter_aware_distance_policy.py`:
  - α=0 で base と一致
  - α=3, encounter なしで base と一致
  - 単純ペア (1人 vs 1人) で式どおり
  - buddy atom (2人 vs 1人) で平均化
4. `tests/infrastructure/grouping/test_proximity_greedy_property.py` (追記):
  - **Tokyo 二オフィスシナリオ**: 同オフィス 4 人 + 異オフィス 4 人 + 同オフィス内で多数の encounter → 出力 party のうち少なくとも 1 つは両オフィス mix を含む
5. 既存テストが破壊変更で落ちる場合は最小修正で追従

### Step 10: 検証

1. `make lint && make test` を全 green に
2. `make smoke` で実 DB 越しに動作確認 (encounter 履歴の効果は seed の party 数次第)
3. `eval/plot_alpha_sensitivity.py` を実行して α=3 の挙動を確認 (画像は `eval/out/` に保存)

## 検証観点


| 観点                            | 確認方法                |
| ----------------------------- | ------------------- |
| 数式どおりに effective distance が出る | unit test           |
| α=0 で base と完全一致 (後方互換)       | unit test           |
| 90 日減衰 (1/e)                  | unit test           |
| window 超は完全無視                 | unit test           |
| バディ atom で平均化                 | unit test           |
| 二オフィス mix が起きる                | property test       |
| smoke (実 DB) でエラーなくレスポンス返る    | manual `make smoke` |
| α=3 が直感に合う                    | `eval/` 可視化で目視      |


## 未確定事項

- backend `make seed/up` の seed 内で encounter 履歴がどの程度仕込まれるか (= smoke で encounter 効果を見るには手動で party データ追加が必要かも)
- α / decay_days の最適値はリリース後の運用ログで見直す予定
- `MATCHMAKER_ENCOUNTER_ALPHA=0` で機能 OFF できるが、これを公式に「無効化フラグ」として README に書くべきか

## 進捗メモ

- 2026-04-29: design doc + exec plan 起票, eval/ + 可視化スクリプト追加, 実装着手

