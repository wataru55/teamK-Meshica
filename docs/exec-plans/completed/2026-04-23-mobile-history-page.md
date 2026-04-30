# 実行計画: mobile 履歴画面のロジック接続

## 目的

`HistoryPage` を static モックから実データ表示へ切り替え、`InteractionService.ListParties` を `ApiService -> Repository -> UseCase -> Controller -> Page` の流れで接続する。

## 対象範囲

- `mobile/lib/data/` の履歴取得経路に例外変換を適用する
- `mobile/lib/domain/usecase/` に履歴一覧取得 use case を追加する
- `mobile/lib/presentation/pages/history/` に controller、表示整形、UI state 分岐を追加する
- `mobile/lib/i18n/` と `mobile/docs/design-doc/history.md` を今回の UI 仕様に合わせて更新する
- `mobile/test/` に use case / controller / formatter / widget test を追加する

## スコープ外

- backend / proto 契約の変更
- 履歴一覧のページネーション
- フィルターチップの backend 連携
- 履歴一覧のリアルタイム更新

## 前提

- 仕様は `mobile/docs/design-doc/history.md` を正とする
- 履歴一覧の並び順は backend の返却順をそのまま採用する
- フィルターチップは MVP では装飾のみとし、表示切り替えは持たせない
- error state は `HistoryPage` の一覧領域内中央に `AlertDialogSheet.error` を表示する
- `GroupChatRoute` の引数名は既存の `groupId` を維持し、`party.id` をそのまま渡す

## 実施ステップ

1. 履歴取得 use case と controller を追加する
2. `HistoryRepositoryImpl` に repository 境界の例外変換を適用する
3. `HistoryPage` を `AsyncValue.when` ベースの loading / success / empty / error に置き換える
4. `HistorySummary` から履歴セル表示モデルへの整形を presentation extension に追加する
5. i18n と design doc を更新し、不要になった旧 `lib/pages/history_page.dart` を削除する
6. 関連 unit test / widget test を追加し、生成と検証を行う

## 検証観点

- `InteractionService.ListParties(ListPartiesRequest())` が mobile から呼ばれる
- `last_message` あり / なしの両方を正しく描画できる
- `loading / success / empty / error / retry` を履歴画面で扱える
- セル押下で `party.id` を使ったチャット遷移が動作する
- repository 境界で外部例外が `AppException` 系へ変換される
