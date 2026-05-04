# 設計ドキュメント一覧

このディレクトリには、人間と AI の両方にとって長期的に意味を持つ設計知識を置きます。

## 文書一覧

- `core-beliefs.md`: agent-first 開発の基本思想
- `load-testing-auth-bypass.md`: PERMAN 認証を使わず負荷試験用 user で RPC を叩くための設計
- `load-testing.md`: ランチ時間帯のマッチング集中を想定した負荷試験設計
- `ml-python-multi-container-serving.md`: ML Python 系 gRPC services を既存 ECS Python task に multi-container 同居させる serving 設計
- `repo-topology.md`: `mobile`、`backend`、`ml` の分割構造と責務
- `../WORKFLOW.md`: AI 駆動開発の基本ワークフロー

## ルール

- 複数領域に影響する判断は design docs に残す
- 文書は簡潔に保ち、関連コードや計画にリンクできる状態にする
- 古くなった文書は、黙って放置せず obsolete を明示する
