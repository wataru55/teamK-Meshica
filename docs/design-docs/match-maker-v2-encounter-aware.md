# match-maker-v2 Encounter-Aware Distance Policy

- Status: Accepted
- 関連 issue: (TBD)
- 対応する exec plan: [docs/exec-plans/active/2026-04-29-match-maker-v2-encounter-aware.md](/Users/s30000/Downloads/fresh26-team-k/docs/exec-plans/active/2026-04-29-match-maker-v2-encounter-aware.md)
- 前提となる設計: [docs/design-docs/match-maker-v2-proximity-greedy.md](/Users/s30000/Downloads/fresh26-team-k/docs/design-docs/match-maker-v2-proximity-greedy.md)

## 1. 背景

`match-maker-v2` の `ProximityGreedyAlgorithm` は現状「物理距離 (Haversine) のみ」でグループを成長させる。しかし東京には CA本社 (渋谷) と AbemaTowers (中央区) の **2 オフィス (約 1km)** が存在し、出社者だけで埋めると「同オフィス同士の数百 m クラスタが優先的にマッチ」しやすい。結果、同じオフィス内で同じ顔ぶれが何度もマッチする「内部シャッフル」が起きる。

本 design doc では「過去の同席履歴」を距離ポリシーに織り込み、**「最近会った人ほど距離が遠く感じる」** ことで多様性を担保する。

## 2. ゴール / 非ゴール

### ゴール

- 「物理距離が同程度の候補がいるとき、最近の出会いが少ない候補を優先する」挙動を `ProximityGreedyAlgorithm` に乗せる
- 距離が圧倒的に近いケースでは依然として距離が支配する (= 「距離 > 出会い」優先順)
- ERD に encounter 専用テーブルが無いので、`PARTY_MEMBERSHIP` JOIN から導出する
- 既存テスト (proximity-greedy 系) は全部 green を保つ
- DI 切替で「encounter 機能 OFF」も維持できる (= `HaversineDistancePolicy` のままにできる)

### 非ゴール

- タグ親和度・部署多様性・年齢など他の要素 (別 PR)
- 自前 encounter テーブルの新設 (PARTY 派生で十分)
- `MatchScoringPolicy` (team-level) 実装
- backend / mobile / proto 変更
- 本番 docker-compose 変更
- alembic マイグレーション追加 (PARTY_MEMBERSHIP は既存)

## 3. 確定事項

| 項目 | 値 | 根拠 |
|---|---|---|
| encounter 元データ | `party_memberships` JOIN `parties` | ERD に専用テーブル無し |
| カウント対象 status | `active` + `archive` のみ | 確定済みマッチのみ。`waiting` は会ってない、`canceled` は無効化扱い |
| 出会い時刻 | `parties.created_at` | party 確定時刻を使う (membership.created_at とほぼ同じ) |
| 減衰関数 | exponential | v1 の `encounter_freshness` を踏襲 |
| `decay_days` | 90 日 | 3 ヶ月で重み 1/e (≈ 0.37) |
| `window_days` | 365 日 | 1 年超は完全無視 |
| 合成方式 | `eff = haversine × (1 + α · encounter_decay)` | 案 C (距離 × 倍率) |
| `α` | **3** | 同オフィス 100m を 3 回会ったら異オフィス 1km と等価 (詳細 §6) |
| データ構造 | `MatchCandidate.encounters_with: Mapping[UserId, tuple[datetime, ...]]` | 既存 repo 拡張で済む (案 X) |
| バディ atom の取り扱い | atom 内 user_ids 全組のペア encounter を平均 | 過大ペナルティ防止 |

## 4. データソース

### 4.1 SQL イメージ

```sql
SELECT
  pm_a.user_id        AS user_a,
  pm_b.user_id        AS user_b,
  p.created_at        AS occurred_at
FROM party_memberships pm_a
JOIN party_memberships pm_b
  ON pm_a.party_id = pm_b.party_id
 AND pm_a.user_id <> pm_b.user_id
JOIN parties p ON p.id = pm_a.party_id
WHERE p.status IN ('active', 'archive')
  AND p.created_at >= :as_of - interval '365 days'
  AND pm_a.user_id = ANY(:user_ids)
  AND pm_b.user_id = ANY(:user_ids);
```

- 2 方向に対称 (a→b と b→a 両方返る) で良い。アプリ層で `(min, max)` キーに正規化する
- 1 query で全ペア取得 → Python 側で `Mapping[UserId, tuple[datetime, ...]]` に詰める
- 既存 `PostgresMatchCandidateRepository.find_in_regions` の中で **同じトランザクション内** に追加 query を実行 (1 リクエスト = 1 SQLAlchemy `Session`)

### 4.2 取得タイミング

`find_in_regions` 完了後、対象に確定した user 群 (region 内 user) のみを対象に encounter を取りに行く。region 外 user は最終的に unmatched なので encounter 不要。

## 5. 主要型と命名

### 5.1 domain layer

- `domain/encounter/model/past_encounter.py`
  - `PastEncounter(peer: UserId, occurred_at: datetime)` (frozen dataclass)
  - v1 の `party_id` フィールドは **持たない** (本実装ではアグリゲート集計しか使わない)
- `domain/matching/service/encounter_policy.py`
  - `EncounterPolicy` (Protocol): `weight(encounters: Sequence[PastEncounter], as_of: datetime) -> float`
- `domain/matching/model/match_candidate.py` (修正)
  - `encounters_with: Mapping[UserId, tuple[datetime, ...]]` を追加 (現行 `encounters_by_peer: Mapping[UserId, int]` を **置換**)

### 5.2 infrastructure layer

- `infrastructure/policy/exponential_decay_encounter_policy.py`
  - `ExponentialDecayEncounterPolicy(decay_days: float = 90.0, window_days: float = 365.0)`
  - `weight(encounters, as_of) -> float`: Σ exp(-days_ago / decay_days), days_ago > window_days は 0
- `infrastructure/policy/encounter_aware_distance_policy.py`
  - `EncounterAwareDistancePolicy(base: DistancePolicy, encounter_policy: EncounterPolicy, alpha: float, candidates: Mapping[UserId, MatchCandidate], as_of: datetime)`
  - `distance_meters(a: MatchAtom, b: MatchAtom) -> float`
  - 中身: `base_dist × (1 + α × avg_encounter_weight)` (avg は a/b の user_ids 全組合せの平均)
- `infrastructure/repository/postgres_match_candidate_repository.py` (修正)
  - `find_in_regions` の中で encounter 集計クエリを追加し、`MatchCandidate.encounters_with` を埋めて返す

### 5.3 DistancePolicy インタフェースの変更

`DistancePolicy.distance_meters` の引数を **`Location` から `MatchAtom` に変更** する。理由:

- encounter aware ポリシーは user_ids を見る必要がある (Location 単独では encounter を引けない)
- 既存実装 (`HaversineDistancePolicy`) は内部で `atom.representative_location` を使うだけなので追従コストは小さい

これは v2 内部のみの破壊的変更で、外部 (proto / backend) には一切波及しない。

### 5.4 既存 `encounters_by_peer: Mapping[UserId, int]` の扱い

現状のフィールドは **誰も使っていない** (=ダミー)。型を `Mapping[UserId, tuple[datetime, ...]]` に置換し、フィールド名も `encounters_with` に rename する。

## 6. アルゴリズム詳細 (α=3 の根拠)

### 6.1 Tokyo 二オフィス前提

- CA本社 と AbemaTowers の距離は **約 1km**
- 自宅勤務 = オフィスから半径 5km 以内
- 現実的なペア距離レンジ: 0 ~ 11km

### 6.2 「内部シャッフル」が起きる典型条件

| ペア | 物理距離 |
|---|---|
| 同オフィス, 出社 × 出社 | 0 ~ 300m |
| 異オフィス, 出社 × 出社 | ~1km |
| 同オフィス, 自宅 × 自宅 | 0 ~ 10km |
| 異オフィス, 自宅 × 自宅 | 1 ~ 11km |

「同オフィス出社 (100m)」 vs 「異オフィス出社 (1km)」は距離だけだと **10 倍差**。greedy はずっと前者を選ぶ → シャフル発生。

### 6.3 α=3 の効き目

```
eff(a,b) = haversine(a,b) × (1 + 3 × encounter_decay)
```

| ペア | 物理 | encounter | enc_decay | eff |
|---|---:|---:|---:|---:|
| 同オフィス, 出社, 初対面 | 100m | 0 回 | 0.0 | **100m** |
| 同オフィス, 出社, 今日 1 回 | 100m | 1 回 | 1.0 | 400m |
| 同オフィス, 出社, 今日 3 回 | 100m | 3 回 | 3.0 | **1000m** |
| 異オフィス, 出社, 初対面 | 1000m | 0 回 | 0.0 | **1000m** ← 同オフィス 3 回会った人と等価 |
| 同オフィス, 自宅 × 自宅 | 5000m | 0 回 | 0.0 | 5000m |
| 異オフィス, 自宅 × 自宅 | 8000m | 0 回 | 0.0 | 8000m |
| 同オフィス, 出社, 半年前 1 回 | 100m | 1 回 (180 日前) | 0.135 | 140m (ほぼ初対面) |

→ 「最近 3 回会った同オフィス出社の友人」と「異オフィス出社の初対面」が等価。これより会っていれば異オフィスを優先。距離が大きく違う home-home パターンでは依然として距離が支配する。

### 6.4 buddy atom (= 2 人 1 組) の扱い

atom A の user_ids = (u1, u2)、atom B の user_ids = (u3) なら、ペアは (u1,u3), (u2,u3) の 2 通り。それぞれの encounter weight を計算し、**平均** を取る。これにより atom サイズに拠らない公平な比較になる。

## 7. ディレクトリ構成 (差分)

```
ml/match-maker-v2/
├── eval/                                                  # NEW (gitignore 対象)
│   └── plot_alpha_sensitivity.py
├── src/
│   └── matching/
│       ├── domain/
│       │   ├── encounter/                                 # NEW
│       │   │   ├── __init__.py
│       │   │   └── model/
│       │   │       ├── __init__.py
│       │   │       └── past_encounter.py
│       │   └── matching/
│       │       ├── model/match_candidate.py               # MODIFY (encounters_with)
│       │       └── service/
│       │           ├── distance_policy.py                 # MODIFY (Location → MatchAtom)
│       │           └── encounter_policy.py                # NEW
│       └── infrastructure/
│           ├── policy/
│           │   ├── exponential_decay_encounter_policy.py  # NEW
│           │   ├── encounter_aware_distance_policy.py     # NEW
│           │   └── haversine_distance_policy.py           # MODIFY (atom signature)
│           ├── repository/
│           │   ├── _orm.py                                # MODIFY (PartyMembership/Party)
│           │   └── postgres_match_candidate_repository.py # MODIFY (encounter JOIN)
│           └── grouping/
│               └── _pairwise_distance_matrix.py           # MODIFY (atom signature)
├── src/server.py                                          # MODIFY (DI: EncounterAware を組み立て)
└── src/tests/
    ├── domain/encounter/test_past_encounter.py            # NEW
    ├── infrastructure/policy/
    │   ├── test_exponential_decay_encounter_policy.py     # NEW
    │   └── test_encounter_aware_distance_policy.py        # NEW
    └── infrastructure/grouping/
        └── test_proximity_greedy_property.py              # APPEND (Tokyo 二オフィス)
```

## 8. テスト戦略

| 層 | テスト | 内容 |
|---|---|---|
| unit | `test_past_encounter.py` | 値検証 |
| unit | `test_exponential_decay_encounter_policy.py` | 数値テスト (今日 1 回, 90 日前 1 回, 365 日超 1 回, 重畳和) |
| unit | `test_encounter_aware_distance_policy.py` | 案 C 数式検証, atom 平均, α=0 で base と一致 |
| property | `test_proximity_greedy_property.py` (追記) | **Tokyo 二オフィスシナリオ**: 同オフィス出社 N 人 + 異オフィス出社 M 人 + 既 encounter 多数 → 出力 party は両オフィス mix を含む |
| e2e | (既存) | 全部 green を維持 |

## 9. 観測性

`MatchingObserver` に encounter ログを 1 行追加 (任意):

```
matching_phase=scoring algorithm=proximity-greedy alpha=3.0 encounter_pairs=12 mean_decay=1.4
```

## 10. 既存コードへの影響範囲

- `DistancePolicy` シグネチャ変更 → 既存 `HaversineDistancePolicy`, `PairwiseDistanceMatrix` 修正
- `MatchCandidate.encounters_by_peer` (未使用フィールド) → `encounters_with: Mapping[UserId, tuple[datetime, ...]]` に置換
- `server.py` の DI で `HaversineDistancePolicy` を `EncounterAwareDistancePolicy` に差し替え
- proto / mobile / backend 側変更なし

## 11. 性能の見立て

- region 内 user N 人, K 個の過去 party 平均 → encounter ペア数 ≦ N²/2 (上限)
- N=100, K=10 でも encounter 数 < 数千 → メモリも CPU も問題なし
- SQL 1 回の JOIN cost: `parties.status` インデックス + `party_memberships.party_id` 複合キーで効率良い
