# mobile タスク分解粒度

mobile 領域で親 issue や design doc から実装タスクへ分解するときの基本粒度を定義します。

## 基本方針

- mobile 領域は、原則として次の粒度で分解する
- 1 つの子 task は 1 つの責務に絞る
- 既存実装がある場合は再利用し、不足分だけを task にする
- その機能で不要な層は無理に task 化しない

## 基本粒度

1. デザインドック
2. ドメインモデル作成
3. APIサービス
4. リポジトリ
5. UI
6. UI state 繋ぎ込み

## 各粒度の役割

### 1. デザインドック

- 対象画面、状態、API 契約、未確定事項、スコープ外を整理する
- loading / empty / failure / success を明示する
- 他領域への依存は code ではなく docs に残す

### 2. ドメインモデル作成

- feature が扱う entity / value object / state の基礎型を定義する
- backend response をそのまま UI の暗黙仕様にしない
- generated source が必要なら、この task に含める

### 3. APIサービス

- backend 契約を呼び出す client / service 層を作る
- connectrpc や transport 周りの責務をここに閉じ込める
- エラー変換の入口もここで明確にする

### 4. リポジトリ

- APIサービスの結果を domain / presentation が使いやすい形にまとめる
- 複数 source の合成、変換、例外の吸収を担当する
- UI が backend 契約へ直接依存しない境界を作る

### 5. UI

- 画面、widget、表示レイアウト、見た目の状態表現を作る
- この段階では見た目と入力導線を主責務にする
- UI 実装時は `mobile/docs/reference/DESIGN.md` を参照する

### 6. UI state 繋ぎ込み

- Riverpod / Hooks を使って UI と repository / domain state を接続する
- 読み込み、再試行、分岐、遷移、ユーザー操作の反映を実装する
- observable state、selector、必要な analytics event を明示する

## 推奨する依存順

原則として、次の順で依存を組む。

1. デザインドック
2. ドメインモデル作成
3. APIサービス
4. リポジトリ
5. UI
6. UI state 繋ぎ込み

UI と UI state 繋ぎ込みは分けることを基本とする。
ただし、変更がごく小さく責務が混ざらない場合だけ、レビュー可能性を保ったうえでまとめてよい。

## 分解時の注意

- 同じファイルに変更が集中する場合は、無理に並列化しない
- 同じ generated source を触る変更は同じ task に寄せる
- state 管理の判断が未確定な状態で UI task を先行させない
- 単一領域 task では `mobile/` 配下だけを編集対象にする

## 参照先

- `mobile/AGENTS.md`
- `mobile/ARCHITECTURE.md`
- `mobile/docs/rules/architecture.md`
- `mobile/docs/rules/layout.md`
- `mobile/docs/reference/DESIGN.md`
- `mobile/docs/rules/errors.md`
