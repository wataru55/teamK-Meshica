# 実行計画: 3領域分割とAI向けドキュメント整備

## 目的

`mobile`、`backend`、`ml` の 3 領域を前提に、AI が担当境界とローカル文脈を読み取れるリポジトリ構成へ更新する。

## 対象範囲

- ルート `README.md` と AI 入口文書（`AGENTS.md` / `CLAUDE.md` / `GEMINI.md`）を更新する
- 各領域に `AGENTS.md` を追加する
- 各領域に `ARCHITECTURE.md`、`docs/`、`src/` の足場を追加する
- リポジトリ分割構造を説明する docs を追加する
- プロダクト設計シートに基づいて product docs を具体化する
- 共有 docs と各領域 docs を日本語化する
- MVP 機能として `ログイン`、`ランダムマッチメイキング`、`チャット` の知識を追加する

## 制約

- リポジトリはコード実装より docs と知識を中心に保つ
- backend のレイヤールールは維持する
- 未確定の技術選定を勝手に固定しない

## 未解決事項

- 各領域が将来的に独立 deploy 単位になるか
- mobile の採用技術
- backend の採用フレームワーク
- ml を library として呼ぶか service として呼ぶか

## 実施ステップ

1. 現在の docs と設計シートの内容を確認する
2. ルートの案内文書を 3 領域構成に合わせて更新する
3. 各領域にローカル `AGENTS.md`、`ARCHITECTURE.md`、`docs/`、`src/` を用意する
4. 共有 docs にプロダクト意図、MVP スコープ、構造ルールを書く
5. 英語の文書を日本語へ統一する
6. リポジトリルール検証を実行する

## 検証ステップ

1. 新しいディレクトリと markdown が存在することを確認する
2. ルート docs と各領域 docs の整合性を確認する
3. `python3 scripts/lint_repo_rules.py` を実行する

## 判断ログ

- Decision: `mobile`、`backend`、`ml` のトップレベル分割を採用する
  Reason: AI が担当境界を誤解しにくくするため
- Decision: backend のレイヤールールはルート `ARCHITECTURE.md` と `backend/ARCHITECTURE.md` で扱う
  Reason: 共有ルールとローカルルールの両方から見えるようにするため
- Decision: MVP のマッチングは最初は完全ランダムでよい
  Reason: まずは end-to-end の体験成立を優先するため

## 次の作業

- 領域間の API 契約文書を増やす
- 各領域の stack-specific docs を追加する
- 将来の ML 高度化に備えた backend との契約を詳細化する
- AI の使い方を README に明記する
- ルート AI 入口文書を短い目次として保ち、詳細知識は `docs/` に逃がす
