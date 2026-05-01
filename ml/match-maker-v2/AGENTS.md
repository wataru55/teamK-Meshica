# ml/match-maker-v2 領域ガイド

`Meshica` のマッチメイキング (v2: 距離・拠点を考慮) を担当します。
v1 (`../match-maker/`) は random / tag-greedy 系。本 v2 は **距離 + 拠点 (region)** に特化した `ProximityGreedyAlgorithm` を提供します。

## 重要文書 (順に読む)

1. ルートの `[../../AGENTS.md](../../AGENTS.md)` (= 全領域共通の入口)
2. `[../AGENTS.md](../AGENTS.md)` (= ml 領域の入口、v1 ルール)
3. `[RULES.md](RULES.md)` ← **本領域の規範。コード変更前に必ず読む**
4. `[../../docs/design-docs/match-maker-v2-proximity-greedy.md](../../docs/design-docs/match-maker-v2-proximity-greedy.md)` (= 本領域の設計の正本)
5. `[../../docs/exec-plans/active/2026-04-28-match-maker-v2.md](../../docs/exec-plans/active/2026-04-28-match-maker-v2.md)` (= 本領域の実装計画)
6. `[../../ARCHITECTURE.md](../../ARCHITECTURE.md)`
7. `[../match-maker/AGENTS.md](../match-maker/AGENTS.md)` (= v1 のルール、本 v2 でも継承)

## 技術選定

Python 3.12 / uv / ruff / pytest / hypothesis / gRPC / **SQLAlchemy 2.0 / GeoAlchemy2** / psycopg 3 / ECS Fargate

## 対象範囲

| 機能 | MVP | 概要 |
|---|---|---|
| 距離考慮マッチメイキング | Yes | 各 region 内で `ProximityGreedyAlgorithm` (= max-min seed + complete-linkage 風 chain) でチームを組む |
| 拠点 (region) 割当 | Yes | 拠点座標 + 半径円。拠点圏外は unmatched |
| buddy 同 region 制約 | Yes | 異 region の buddy は `unmatched_buddy_ids` |
| 将来のスコアリング拡張 | port のみ | `MatchScoringPolicy` Protocol を提供。実装は別 PR |

## ディレクトリ構造

```
src/matching/
├── domain/                                     # bounded context = matching (1 集約のみ)
│   ├── model/                                  # User, Buddy, Party, Atom, MatchingResult, Location, Region, PastEncounter, group_size, ...
│   ├── repository/                             # UserRepository (port)
│   └── service/                                # GroupingAlgorithm, DistancePolicy, EncounterPolicy, MatchScoringPolicy, ...
├── application/                                # use_case + フェーズ values
├── infrastructure/
│   ├── grouping/                               # ProximityGreedyAlgorithm + 内部 class 群
│   ├── region/                                 # default regions ファクトリ
│   ├── repository/                             # SQLAlchemy + GeoAlchemy2
│   └── policy/                                 # *Policy port の具象 (Haversine, EncounterAware, ExponentialDecayEncounter, ...)
└── interface/grpc/
```

## ルール

詳細は `[RULES.md](RULES.md)` を参照。要点のみ:

- class-first (処理単位は class、module-level 関数の羅列を避ける)
- value object の構築は **classmethod factory** に集約 (`from_xxx`, `build`, `Location.average` 等)
- service 抽象化は **Protocol port + 別 class 具象** (`Optional[Service]` で None 分岐しない)
- domain 層は外部 (infrastructure / interface / application) を知らない
- 拠点追加は `infrastructure/region/default_regions.py` の編集だけで完結
- proto は変更しない、依存はバージョン固定 + stable 版 + lock 整合

## v1 との関係

- v1 (`../match-maker/`) は **当面残す** (本 PR では削除しない)
- backend の gRPC 接続先は別途運用判断で v1 → v2 に切り替える
- v1 の eval スクリプト (`scripts/eval/generate_and_evaluate.py`) は **golden test の参考** として読む
- v1 のルール / 設計判断は v2 でも有効 (`RULES.md` は v1 ルールを継承して書いている)
