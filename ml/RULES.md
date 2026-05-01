# ml/match-maker-v2 細則 (RULES)

`AGENTS.md` から参照される本領域の規範ファイル。
全ての変更はこのルールに従うこと。違反する場合は `AGENTS.md` / `RULES.md` 自体の更新を先に行う。

## 1. 品質基準

- MVP であってもリリース品質を維持する。「とりあえず動く」コードは許容しない
  - `make lint` / `make test` を必ず通すこと
  - 抽象化・命名・責務分離を手を抜かない
  - シンプルさを優先するが、拡張点 (port) は省略しない

## 2. クラス設計 (class-first)

- **処理単位は原則 class** で表現する。状態と振る舞いをまとめた class を優先し、module-level の pure 関数の羅列は避ける
  - 例外: 1〜2 行の純粋ヘルパー、データクラス、定数
  - 1 回の処理実行ごとに状態を持つ場合は専用の executor class (例: `_GroupingExecution`) として表現する

## 3. ファクトリ命名

**value object / dataclass を入力から組み立てる construction logic は、その型自身の classmethod ファクトリ** に置く。
`build_xxx(...)` / `make_xxx(...)` 等の module-level 関数を別途切り出して並べない。

- 命名規則
  - 生の入力から組み立てる: `from_xxx(...)`
    - 例: `Region.from_anchors`, `RegionSplit.from_assignment`, `Atom.from_single` / `from_buddy`
  - 入力を分類して valid / invalid 等の構造を作る: `build(...)`
    - 例: `ClassifiedCandidates.build`
  - ドメイン特有の算出: 意味を表す動詞
    - 例: `Location.average`
- construction の細部 (3〜10 行の純粋 helper) は同ファイル内の module-private `_xxx` 関数として並置してよい
- **例外**: 外部データソース (定数群・設定・env) を選んで集約する factory は対象外で、module-level 関数のままでよい
  - 例: `build_default_regions` は anchor 定数を domain model 外で管理するための関数

## 4. サービス抽象化 (Protocol port + 具象 class)

- **抽象化が必要な service は Protocol を port、具象を別 class** とする
  - port 例: `UserRepository`, `GroupingAlgorithm`, `DistancePolicy`, `MatchScoringPolicy`
- 同一 port に対する別具象は **必要になったときに追加** する。`Optional[Service]` で None 分岐を持たせて回避しない
  - テスト用の振る舞いも、port を共有する具象としてプロダクション側に置くか、テストファイル内の薄い stub を fake として作る
- `*Policy` Protocol の具象実装は `infrastructure/policy/` に集約する (将来のタグ・部署・出会い回数 policy も同所)

## 5. domain / application / infrastructure / interface の依存方向

- `domain/` は他層 (`application/`、`infrastructure/`、`interface/`) を **import しない**
- `application/` は `domain/` のみ参照可
- `infrastructure/` と `interface/` は `domain/` と `application/` を参照可、相互に直接依存しない
- domain 内部 (`model/` / `repository/` / `service/`) では:
  - `model/` は `model/` 内で完結 (例: `User` が `UserId` / `Location` を import するのは OK)
  - `repository/` (port) と `service/` (port) は `model/` を参照可、互いに参照しない

## 6. 拠点 (region) 拡張

- **拠点追加は `infrastructure/region/default_regions.py` の編集だけで完結** すること
- アルゴリズム本体・use_case・interface 層は region 数に依存しない
- region 半径は **domain にデフォルトを持たせず**、必ず `radius_meters` を引数で受ける (env / config で決定)

## 7. backend との契約

- proto は変更しない。変える場合は別 PR + 設計議論
- backend の undocumented field に依存しない
- マッチングが失敗したときの fallback は本領域の design doc に残す

## 8. 編集スコープ

- 単一領域タスクでは `ml/match-maker-v2/` 配下だけを編集する
- 共通ルール (root / ml 全体) を変えるときは `../../AGENTS.md` または `../AGENTS.md` を更新する

## 9. 依存追加 (Supply Chain)

- root の `Dependency / Supply Chain Policy` を厳守する
  - バージョン固定 (`==`)、`^` `~` `latest` 禁止
  - 公開から 7 日以上経過した stable 版
  - lock ファイル (`uv.lock`) と整合
  - install script を実行する新規パッケージの追加は避ける (pre-built wheel 優先)
- 新規依存は `pyproject.toml` の `dependencies` または `dev` に追記し、`uv sync` で lock を更新する

## 10. 観測性 (logging)

- application 層 (use_case) では `matching.logger.get_logger(__name__)` を直接呼んでログを出す
- log は **human-readable な 1 行 f-string** で書く (例: `f"matching_completed algorithm={...} parties={...}"`)
  - 構造化メトリクス (集計値、count、distribution) は将来 OpenTelemetry metrics で送る前提。`extra={...}` での log enrichment は使わない
- log は「ML service 自身の健全性検知に必要なクリティカル指標」に絞る (= 集計値のみ。per-entity ログは出さない。breakdown は backend DB 集計で行う)
- イベント名は安定キーで揃える (`matching_completed`, `grpc_server_started`)
- 自サービスが gRPC/REST response で返したデータを下流が DB 永続化する場合、その内訳を log に出さない (= DB 集計可能)

## 11. Contract と dead code

- Protocol / repository / API の docstring は **契約 (contract)** として扱う
- contract が「絶対起こらない」と保証している case を再 check する防衛コードは **dead branch** として削除する
- `if x is None` 系のチェックを見つけたら、削除前に必ず以下を trace する:
  1. contract が保証して起こり得ないケース? → 削除対象
  2. contract の出力を受けて next step に進む primary logic? → 残す
- `silent dead branch` (= 静かに degraded path に流す) と `fail-fast guard` (= 即 raise / assert) は別カテゴリ:


| 種類                     | 例                                                    | 判断  |
| ---------------------- | ---------------------------------------------------- | --- |
| **silent dead branch** | `if x is None: append_to_invalid()` (contract が排除済み) | 削除  |
| **fail-fast guard**    | `if x is None: raise ValueError(...)` (上流バグの即検知)     | 残す  |


- defensive な `else None` / `if foo is None: pass` 等が Optional 型の narrowing 目的で必要な場合は `assert x is not None` で型ガードしつつ意図を明示する (`-O` mode を使わないこと前提)

## 12. Tell, don't ask: entity の知識は entity の method に置く

- 「entity X が member / 状態について何を知っているか」を問う logic は **entity X の method** として置く。application 層の private helper として外出ししない
  - 例:
    - `Buddy.resolve_users(users)` ← ❌ application の `_resolve_buddy_users(buddy, users)` ではなく
    - `Buddy.shared_region(users)` ← ❌ `_region_split.py` の `_place_buddies()` ではなく
- application 層は **薄い orchestrator** として、domain method を組み合わせるだけに留める

## 13. Pure value object と algorithmic computation の分離

- pure value object (`Location`, `UserId`, `Region` 等) は data field と invariant validation のみ持つ
- algorithmic computation (距離計算、scoring, matching) は **dedicated calc / policy class** に分離する
  - 例: `CalcDistance.haversine_meters(a, b)` ← ❌ `Location.distance_meters_to(other)` ではなく
- 理由:
  - 同 value に対して複数の計算手法を試せる (haversine / vincenty / road distance...)
  - value object のテストが軽量 (data invariant のみ)
  - 計算手法の差し替え時に value object 側に変更が及ばない

## 14. プロダクション要件で justify されない正規化を入れない

- `__post_init_`_ での sort / 正規化 / 派生フィールド計算は、**production consumer が要求する場合のみ** 行う
- テスト stability のためだけの正規化は domain には入れない (= テスト側で sort する)
- 例: `Party.members` は grouping algorithm が組み立てた順をそのまま保持。テスト比較用の sort はテスト側で行う

## 15. 単発使用の抽象化を増やさない (YAGNI)

- 以下に該当するコードは **削除 / インライン化** する:
  - 呼び出し皆無の orphan な property / method / field / function
  - **1 ヶ所** からしか呼ばれない private helper 関数 (= 名前で抽象化が伝わるなら例外)
  - **1 consumer** しか持たない wrapper class (例: 1 use case 専用の observer)
- 「将来必要になるかも」を理由に抽象化を先取りしない。必要になった時に作る

## 16. テスト削除と置換の判断基準

- 削除する dead branch / dead code をカバーしている test は連動して削除する
- 削除前に「同じ挙動を **integration / E2E test で別経路 pin** できているか」を確認する
- pin できていない場合は、新しい primary path を pin する **replacement test を追加してから削除** する
- contract に違反する入力を作って dead defensive code を triggers する unit test は **dead test とみなして削除**

