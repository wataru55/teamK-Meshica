# 実行計画: マッチメイキング MVP — ml 側 gRPC サーバー実装

> 正本: `wiki/match-making.md`
> 日付: 2026-04-15
> 領域: **ml**（編集可能: `ml/` 配下のみ）

---

## Overview

backend から gRPC で `user_ids`（UUID 文字列のリスト）を受け取り、ランダムシャッフルでパーティ（4〜6人）に分割して返す gRPC サーバーを `ml/` に実装する。

MVP では ml は完全にステートレス。DB アクセス・Redis・特徴量エンジニアリングは一切行わない。

---

## Goals / Non-Goals

### Goals

- `ml/match-maker/src/` に gRPC サーバー（`MatchmakingService`）を実装する
- `CreateMatches` RPC でランダムシャッフル＆パーティ分割を行う
- proto ファイルを `ml/match-maker/` 配下に配置し、Python コード生成をセットアップする
- `ml/match-maker/src/` にアルゴリズム実装（ランダムシャッフル）を配置する
- pytest でアルゴリズムとgRPCサーバーのテストを書く
- `ml/docs/matchmaking-mvp.md` を具体的な仕様に更新する

### Non-Goals

- DB アクセス（読み取り含む）
- Redis の導入・キャッシュ設計
- 特徴量ベースのスコアリング
- backend 側の実装（MATCH_ENTRY、REST API、プール管理、通知等）
- mobile の画面実装
- デプロイ・インフラ構築

---

## Architecture

### ml の責務

```text
backend ──gRPC──▶ ml (Python / gRPC server)
                    │  1. user_ids を受け取る
                    │  2. ランダムシャッフル
                    │  3. パーティ分割
                    │  4. parties + unmatched を返す
                  ◀──
```

- **入力**: `repeated string user_ids`（UUID 文字列のリスト）
- **出力**: `repeated Party parties` + `repeated string unmatched_user_ids`
- **副作用**: なし
- **DB アクセス**: なし
- **外部依存**: なし（標準ライブラリの `random` のみ）

### ml が知らなくてよいこと

- MATCH_ENTRY テーブルの存在・スキーマ
- プール管理（誰が waiting か）の判定ロジック
- マッチ結果の永続化（PARTY / PARTY_MEMBERSHIP）
- チャットルーム作成・通知
- backend が 10 秒バッチか即時実行かの判断

---

## API Design

### gRPC サービス定義

```protobuf
syntax = "proto3";
package meshica.matching.v1;

service MatchmakingService {
  rpc CreateMatches(CreateMatchesRequest) returns (CreateMatchesResponse);
}

message CreateMatchesRequest {
  repeated string user_ids = 1;
}

message CreateMatchesResponse {
  repeated Party parties = 1;
  repeated string unmatched_user_ids = 2;
}

message Party {
  repeated string user_ids = 1;
}
```

### 契約ルール

- `user_ids` の最低数（≧ `min_party_size`）は **backend が保証** する。ml 側でも防御的にチェックする
- response の `parties` 内ユーザーと `unmatched_user_ids` の和集合は request の `user_ids` と **完全一致** すること
- 空リストで呼ばれた場合は空の response を返す（エラーにしない）
- MatchConfig（`target_size`, `min_size`, `max_size`）は **ml 側が内部設定として持つ**。backend からは渡さない

### proto ファイル配置

```text
ml/
  match-maker/
    proto/
      meshica/
        matching/
          v1/
            matching.proto
    src/
      generated/         ← protoc で生成された Python コード
      matching/
        service.py       ← gRPC servicer 実装
        algorithm.py     ← ランダムシャッフルロジック
        config.py        ← パーティサイズ等の設定
      server.py          ← gRPC サーバー起動
      tests/
        test_algorithm.py
        test_service.py
```

---

## Algorithm

### パーティサイズ設定（ml 内部管理）

| パラメータ | 値 |
|---|---|
| target_size | 4 |
| min_size | 3 |
| max_size | 6 |

### ランダムシャッフル擬似コード

```python
def random_match(
    user_ids: list[str],
    target_size: int = 4,
    min_size: int = 3,
    max_size: int = 6,
) -> tuple[list[list[str]], list[str]]:
    if len(user_ids) < min_size:
        return [], user_ids

    random.shuffle(user_ids)

    num_groups = len(user_ids) // target_size
    remainder = len(user_ids) - num_groups * target_size

    if remainder >= min_size:
        num_groups += 1

    base_size = len(user_ids) // num_groups
    extra = len(user_ids) % num_groups

    parties = []
    idx = 0
    for i in range(num_groups):
        size = base_size + (1 if i < extra else 0)
        parties.append(user_ids[idx : idx + size])
        idx += size

    return parties, []
```

### 端数処理の期待値

| プール人数 | グループ構成 |
|---|---|
| 1〜2 | マッチング不成立（全員 unmatched） |
| 3 | [3] |
| 4 | [4] |
| 7 | [4, 3] |
| 8 | [4, 4] |
| 10 | [5, 5] |
| 13 | [5, 4, 4] |
| 25 | [5, 5, 5, 5, 5] |

---

## Failure Handling（ml 側）

| 状況 | ml の振る舞い |
|---|---|
| `user_ids` が空 | 空の response を返す |
| `user_ids` < `min_size` | `parties=[]`, `unmatched_user_ids=user_ids` を返す |
| 不正な UUID 形式 | ml はバリデーションしない（文字列として扱う） |
| サーバー内部エラー | gRPC `INTERNAL` を返す。backend は `waiting` を維持する（backend の責務） |

### gRPC の deadline

- backend が設定する deadline: **5 秒**（想定）
- MVP のランダムシャッフルは数 ms で完了するため、問題にならない

---

## Implementation Steps

1. `ml/match-maker/proto/` に proto ファイルを配置
2. `protoc` による Python コード生成スクリプトを用意（`ml/match-maker/scripts/generate_proto.sh` 等）
3. `ml/match-maker/src/matching/algorithm.py` にランダムシャッフルロジックを実装
4. `ml/match-maker/src/matching/config.py` にパーティサイズ設定を定義
5. `ml/match-maker/src/matching/service.py` に gRPC servicer を実装
6. `ml/match-maker/src/server.py` に gRPC サーバー起動コードを実装
7. `ml/match-maker/src/tests/test_algorithm.py` にアルゴリズムの単体テストを作成
8. `ml/match-maker/src/tests/test_service.py` に gRPC サービスの結合テストを作成
9. `ml/docs/matchmaking-mvp.md` を本 plan の内容で更新

---

## Validation

- [ ] `test_algorithm.py`: 各プール人数で期待通りのグループ構成になること
- [ ] `test_algorithm.py`: response の user_ids 和集合が request と一致すること
- [ ] `test_algorithm.py`: `user_ids < min_size` で全員 unmatched になること
- [ ] `test_algorithm.py`: 空リストで空 response が返ること
- [ ] `test_service.py`: gRPC 経由で正しい response が返ること
- [ ] `ruff check ml/match-maker/src/` でリントエラーがないこと
- [ ] `python3 scripts/lint_repo_rules.py` が OK であること

---

## Trade-offs

| 判断 | 採用案 | 見送った案 | 理由 |
|---|---|---|---|
| MatchConfig の管理 | ml 内部設定 | gRPC request に含める | 設定変更のたびに proto 更新が不要 |
| UUID バリデーション | しない（文字列扱い） | ml 側でフォーマットチェック | ml の責務外。backend が保証する |
| DB アクセス | MVP ではなし | ml が DB を直接読む | シャッフルに特徴量不要。スコアリング導入時に解禁 |
| 乱数シード | 固定しない | シード固定で再現性確保 | MVP では再現性より単純さ優先。テストではシード固定 |

---

## Backend への依存（ml/docs/ に記録）

ml が backend に期待すること:

- `user_ids` は `len(user_ids) >= min_size` を満たした状態で渡されること
- `user_ids` に重複がないこと
- gRPC の接続先（host:port）は環境変数 or 設定ファイルで ml に渡ること
- response の永続化（PARTY 作成等）は backend の責務

---

## Open Questions

| # | 問い | 影響 | 優先度 |
|---|---|---|---|
| 1 | proto ファイルを backend と共有する方法は？ Git submodule? コピー? | ビルドパイプライン | 中 |
| 2 | gRPC サーバーの listen port は？ | デプロイ設定 | 低 |
| 3 | ヘルスチェック RPC を入れるか？ | ECS Fargate のヘルスチェック | 低 |
| 4 | パーティ最小サイズ 3 人は許容するか？（ユーザー期待は 4〜6） | アルゴリズムの端数処理 | 中 |
