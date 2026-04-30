# 実行計画: mobile プロフィール domain / repository / api service

## 目的

`#103` のプロフィール画面を実データへ接続する前段として、`#131` の DomainModel、`#133` の Repository、`#101` の API service を揃え、後続の state / UI 繋ぎ込みができる土台を作る。

## 対象範囲

- `mobile/lib/domain/model/` にプロフィール用 DomainModel を追加する
- `mobile/lib/domain/repository_interface/` にプロフィール Repository 契約を追加する
- `mobile/lib/data/repository_impl/` にプロフィール Repository 実装を追加する
- `mobile/lib/data/service/` に `UserService` 用 API service を追加する
- 変更内容に対応する unit test を `mobile/test/` に追加する

## スコープ外

- `ProfilePage` / `EditProfilePage` の UI 修正
- state / controller / usecase の実装
- avatar 更新機能
- backend / proto の変更

## 前提

- 仕様は `mobile/docs/design-doc/profile.md` を正とする
- UI は `#162` で実装済みのため、今回は data / domain 層に限定する
- `UpdateMyProfileRequest` の optional field は「未送信なら変更なし」として扱う
- `UpdateMyProfileResponse.user` には `is_login_user` が含まれないため、mobile では自分プロフィール更新として `isLoginUser = true` を補う

## issue 対応範囲

- `#131`: `DomainModel`
- `#101`: `API service`
- `#133`: `Repository`
- まず `#131` 相当の DomainModel を定義する
- その後、API service と Repository を並行で進める

## 実施ステップ

1. profile design doc と既存 mobile 構成を確認し、必要な DomainModel を確定する
2. プロフィール DomainModel を実装する
3. API service と Repository を並行で実装する
4. Repository で proto 契約から DomainModel への変換と dirty field request 組み立てを実装する
5. unit test と `flutter analyze` を通し、後続タスクへ渡せる状態にする

## 検証観点

- DomainModel が self / other を分けず `isLoginUser` を持つこと
- `bio` と `avatarPath` の未設定を nullable で表現できること
- `UpdateMyProfileRequest` が変更された field だけを送れること
- Repository が `GetUserProfile` と `UpdateMyProfileResponse.user` を同じ DomainModel に変換できること
- API service が Connect の `UserServiceClient` を薄くラップしていること

## 進捗メモ

- 着手時点では `domain/` `data/repository_impl/` が未作成
- `mobile/lib/pages/profile_page.dart` `mobile/lib/pages/profile_edit_page.dart` は UI モック段階
- `#188` (`#131`) を squash merge し、DomainModel を `develop` に反映した
- `#189` (`#101`) を squash merge し、profile API service を `develop` に反映した
- `#191` (`#133`) では Repository interface / impl / test を追加し、この exec plan を最終状態へ更新する
- stacked PR は squash merge 前提のため、`#189` と `#191` は merge 前に `develop` を取り込んで依存差分を解消した
- この段階で、`ProfilePage` / `EditProfilePage` を実データへ接続するための domain / data 層が揃う
- `#137` では Riverpod controller、UseCase、current user provider を追加し、UI の state / 実データ繋ぎ込みを完了した
- profile API の本番疎通には auth token と login identity の mobile 側保持実装が引き続き必要
