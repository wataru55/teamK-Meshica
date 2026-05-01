# 実行計画: mobile プロフィール画像アップロードデザインドック

## 目的

issue `#461 [FEATURE] プロフィール画像アップロード` に対し、まず mobile 観点の design doc を作成し、既存の S3 直接画像アップロード基盤と avatar 用 backend RPC をプロフィール編集 UI へ安全に結線できる状態にする。

design doc: `../../../mobile/docs/design-doc/profile-image-upload.md`

## 対象範囲

- `mobile/docs/design-doc/profile-image-upload.md` を新規追加する
- `mobile/docs/design-doc/profile.md` の avatar read-only 前提を、新 design doc 参照へ最小更新する
- `mobile/docs/README.md` の design doc 一覧とステータス表を更新する
- `#461` の実装前提として、画面状態、backend 依存、failure mode、テスト観点を整理する
- user 決定済みの未確定事項を design doc に反映する
- カメラ撮影導線をプロフィール画像アップロードの対象範囲に含める

## スコープ外

- commit、push、PR 作成
- `mobile/lib/` のコード変更
- `mobile/pubspec.yaml` の dependency 追加
- backend / proto / ml 配下の変更
- S3 bucket、CloudFront、IAM、環境変数の設定
- 子 issue 作成や task 分解

## 前提

- `#461` は Native label の mobile タスクとして扱う
- `#462` は `#461` の design doc 作成タスク
- `#427` の画像アップロード基盤では、profile avatar UI への結線を scope 外にしていた
- `mobile/docs/design-doc/image-upload-base.md` は picker、crop、EXIF 削除、resize、quality 圧縮、S3 presigned POST executor の共通仕様を定義済み
- `backend/docs/design-doc/avatar-direct-upload.md` は avatar 用 presigned POST / finalize の backend 仕様を定義済み
- `proto/public/community/v1/user.proto` には `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` が存在する
- 既存 `ProfileApiService` は avatar RPC をまだ wrap していない
- 既存 `ProfileEditPage` は avatar を表示専用として扱っている
- Wiki「クライアントから S3 へ直接画像アップロードするフロー」はユーザー貼付内容を参照し、REST 例は Connect RPC に読み替える
- active exec plan に profile avatar upload 専用 plan は見当たらないため、本 plan を新設する

## issue 対応範囲

- 親 issue: `#461 [FEATURE] プロフィール画像アップロード`
- 今回 issue: `#462 [DESIGN] プロフィール画像アップロードデザインドック`
- 今回対応:
  - `mobile/docs/design-doc/profile-image-upload.md` の作成
  - 本 exec plan の作成
  - `mobile/docs/README.md` への追記
  - `mobile/docs/design-doc/profile.md` の責務分離更新
- 後続候補:
  - `ProfileApiService` / `ProfileRepository` への avatar RPC 結線
  - avatar 用 UseCase / Controller state / UI 導線の実装
  - `ProfilePage` への更新後 avatar 反映
  - widget / controller / usecase / repository tests

## 実施ステップ

1. issue `#461` / `#462` / `#427`、root / mobile docs、mobile rules、既存 profile / image-upload-base design docs、backend avatar direct upload design doc、`user.proto`、既存 mobile 実装、Wiki 貼付内容を確認する
2. `mobile/docs/design-doc/profile-image-upload.md` に目的、責務分離、画面一覧、ユーザージャーニー、画面状態、backend 依存、実装方針、テスト観点、scope 外を記述する
3. `docs/exec-plans/active/2026-05-01-mobile-profile-image-upload.md` を作成し、進捗と決定事項を design doc から分離する
4. `mobile/docs/README.md` の design doc 一覧とステータス表を更新する
5. `mobile/docs/design-doc/profile.md` の avatar read-only 記述を、新 design doc との責務分離に合わせて最小更新する
6. design doc と本 exec plan を相互参照させる
7. レビュー指摘を反映し、`profile-image-upload.md` の責務分離（mock 配置 / 汎用 UseCase との結合 / backend env 名の漏出 / source picker の置き場 / state embed 方針 / CTA 活性条件 / 権限拒否のテスト観点）を更新する
8. レビュー結果を踏まえ、`profile.md` 側に以下の更新が必要かを確認する。必要なら本 issue で追記、不要なら理由を本 plan に残す
   - `Navigator.pop<Profile>(latestProfile)` 戻り値による最新 profile 反映の確定（`profile.md` §14 未確定事項の解消）
   - `ProfileImageIcon` を `cached_network_image` 標準に寄せる方針の追記

## 検証観点

- `mobile/docs/design-doc/profile-image-upload.md` から、`profile.md` と `image-upload-base.md` との責務分離を読み取れること
- Wiki の S3 direct upload flow が、Connect RPC の `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` として読み替えられていること
- upload 用途を client 自由入力にせず、avatar 専用 RPC として扱う方針が明記されていること
- object key、prefix、拡張子、max size、allowed content type を mobile が独自決定しないことが明記されていること
- picker / crop cancel、upload 条件発行失敗、S3 upload 失敗、finalize 失敗の状態が分かれていること
- 画像ライブラリとカメラ撮影の source 選択が scope に含まれていること
- S3 upload 失敗時に finalize しないことが明記されていること
- finalize 成功時の `User.avatar_url` を `ProfileEditPage` / `ProfilePage` に反映する方針が明記されていること
- `ProfileEditPage` から戻る際の最新 profile 反映が、戻り値の `Profile` で統一されていること
- avatar upload の成功 / 失敗表示が SnackBar に統一されていること
- `ProfileImageIcon` の network image 表示を `cached_network_image` に寄せる方針が明記されていること
- dev / mock 起動の avatar upload が no-op 成功として扱われること
- `mobile/docs/README.md` から `design-doc/profile-image-upload.md` へ辿れること
- 実装コードを変更していないこと

## 未確定事項

- なし。`ProfileEditPage` から戻る際の最新 profile 反映は、戻り値の `Profile` で統一する
- なし。avatar upload の成功 / 失敗表示は SnackBar で統一する
- なし。`ProfileImageIcon` の network image 実装は、この issue で `cached_network_image` に寄せる
- なし。dev / mock 起動では avatar upload を no-op 成功にする

## 進捗メモ

- 2026-05-01: `#461` / `#462`、関連 `#427`、root / mobile docs、mobile rules、既存 profile / image-upload-base design docs、backend avatar direct upload design doc、`user.proto`、既存 mobile 実装、Wiki 貼付内容を確認
- 2026-05-01: profile avatar upload 専用の active plan がないことを確認し、本 plan を新設
- 2026-05-01: user 確認により、最新 profile 反映は戻り値、成功 / 失敗表示は SnackBar、network avatar は `cached_network_image`、dev / mock は no-op 成功で確定
- 2026-05-01: `profile.md` §8 `EditProfilePage.success` と §11 実装方針に、`Navigator.pop<Profile>(latestProfile)` 戻り値による最新 profile 反映と `cached_network_image` 標準化を最小追記。`profile.md` §14 未確定事項には元々これらの項目がなく、削除対象なしと判断
- 2026-05-01: design doc レビュー指摘を反映。次の論点を整理した
  - mock 配置: `data/repository_impl/fake/` 配下の fake repository に揃え、`ConnectProfileApiService` の差し替えは取らない
  - 汎用 UseCase との結合: avatar 用 UseCase は `ImageUploadRepository` / `UploadImageWithPresignedPostUseCase` を組み合わせる方針を §11 に明記
  - backend env 名（`AVATAR_UPLOAD_BUCKET` / `AVATAR_URL_BASE`）は backend 正本に閉じ、mobile docs から除外
  - source picker（gallery / camera 選択 UI）は ProfileEditPage 側の責務として §9 に明記
  - avatar upload 状態は `ProfileEditPageState` に sub-state として追加し、`name` / `bio` 保存 state と直交させる方針を §11 に明記
  - §8 の各状態に画像変更 CTA / 保存 CTA の活性条件を明示
  - カメラ / フォトライブラリ権限拒否、端末側でカメラ利用不可のテスト観点を §12 に追加
  - Wiki の REST 不使用は前提節に統合し、§10 から削除
  - OS picker / crop UI は画面一覧から外し、外部 UI として別小節に整理
- 2026-05-01: `#463 [TASK] プロフィール画像アップロード実装` として develop 起点の `463-mobile-profile-image-upload` branch を作成し、mobile 実装に着手
- 2026-05-01: `ProfileApiService` の avatar RPC wrapper、avatar 用 Repository / UseCase、`ProfileEditPage` の avatar upload sub-state / source picker / progress / SnackBar 通知、`ProfileImageIcon` の `cached_network_image` 化、mock no-op 成功実装を追加
- 2026-05-01: `make analyze`、`make test ENV=mock`、`make format-check`、`python3 scripts/lint_repo_rules.py` が成功
