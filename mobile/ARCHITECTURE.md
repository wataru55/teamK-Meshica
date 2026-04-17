# mobile アーキテクチャ

この領域は、`Meshica` のクライアント側体験を担当します。

## 主な責務

- アプリ内ナビゲーション
- 画面構成
- クライアント側状態管理
- UI 近傍の入力検証
- 端末機能との連携
- analytics と観測ポイント

## 境界ルール

- backend の契約には依存してよいが、内部実装には依存しない
- プロダクトフローは docs と UI 状態定義で明示する
- loading、empty、error、retry を first-class な挙動として扱う
- 再利用 UI と feature 固有ロジックを分離する

## MVP で重要な画面

- ログイン画面
- マッチ参加画面
- マッチ結果画面
- チャット画面

## 想定構成

Flutter プロジェクトの慣習に従い、実装コードは `lib/` 配下に置きます。
詳細なディレクトリ配置ルールは `docs/directory_structure.md` を参照してください。
レイヤ責務と依存方向は `docs/architecture.md` を正とします。

```text
mobile/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  assets/
  dart_defines/
  lib/
    di/
    core/
    data/
    domain/
    presentation/
  test/
```
