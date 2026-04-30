# 実行計画: mobile プロフィール画面デザインドック

## 目的

`#103` のプロフィール画面作成に向けて、`#129` の design doc を先に整備し、後続の `#101` `#131` `#133` `#135` `#137` が同じ前提で進められる状態をつくる。

## 対象範囲

- `mobile/docs/design-doc/profile.md` を新規追加する
- `mobile/docs/README.md` の一覧を更新する
- backend 契約は `proto/public/community/v1/user.proto` を参照し、依存関係だけを文書化する

## 背景

- profile 機能は複数 sub issue に分割されている
- backend の proto は先行して作成済みで、`GetUserProfile` と `UpdateMyProfile` が使える
- `avatar_path` は API 契約として定義済みだが、S3 への画像アップロードは未実装である
- mobile 側では自分 / 他人プロフィールの表示差分と、avatar 編集の暫定 stub 挙動を先に固定しておく必要がある

## 実施ステップ

1. issue、mobile docs、proto を確認してプロフィール画面の責務を整理する
2. 自分 / 他人のプロフィール閲覧と編集導線を `mobile/docs/design-doc/profile.md` に記述する
3. `loading / success / error` と編集画面の状態、avatar stub action の扱いを明文化する
4. backend 依存、スコープ外、未確定事項をまとめる
5. `mobile/docs/README.md` を更新し、docs の入口から辿れるようにする

## 検証観点

- 自分 / 他人プロフィールの差分が docs 上で判別できること
- 閲覧画面の状態が `loading / success / error` に揃っていること
- avatar 編集が stub action であり、見た目変化なしの成功扱いと明記されていること
- 後続 issue が参照すべき API 契約とスコープ外事項が明示されていること

## 親 issue `#103` 進捗メモ

- `#129`: 本 exec と `mobile/docs/design-doc/profile.md` を追加し、profile の mobile 仕様を固定した
- `#131` `#101` `#133`: `Profile` DomainModel、Repository、API service を追加し、data / domain 層を実データ接続できる状態にした
- `#135`: `ProfilePage` / `ProfileEditPage` の UI モックを実装した
- `#137`: Riverpod state と UseCase を追加し、`ProfilePage` / `ProfileEditPage` を実データ接続した

## `#137` 完了時点メモ

- `ProfilePage` は `loading / success / error` を持ち、自分 / 他人プロフィールを `is_login_user` で表示分岐できる状態になった
- `ProfileEditPage` は初期値ロード、dirty field だけの保存、保存失敗時の入力保持に対応した
- avatar と organization は design doc 通り read-only に揃えた
- 自分プロフィールの `userId` は暫定の `currentUserIdProvider` で受ける形にし、auth / session 実装から差し替え可能にした
- backend の認証済み token 供給と login identity 保持は未接続のため、profile API の本番疎通は後続 auth タスクに依存する
