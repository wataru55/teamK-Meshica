# 2026-04-17 Mobile Development Automation

## 目的

Flutter mobile 開発で使うローカルコマンド、CI、git hook の入口を揃え、開発者が同じ検証手順をローカルと PR の両方で使える状態にする。

## 対象範囲

- `mobile/Makefile` の検証 target を整理する
- `.github/workflows/flutter_check.yaml` を Makefile ベースに揃える
- `.github/workflows/ci-controller.yaml` で mobile CI の path filter を補強する
- `.githooks/pre-commit` に mobile 向けの軽量チェックを追加する
- mobile の自動化関連ドキュメントを現状に合わせて更新する

## 今回やること

- `mobile/Makefile` に `analyze` `test` `verify` を追加する
- CI の Flutter check で Makefile target を呼ぶようにする
- `proto/public/**` や `buf.gen.mobile.yaml` 変更時にも mobile CI が走るようにする
- pre-commit では repo rule lint を維持しつつ、mobile の staged 変更時だけ軽量な Flutter check を実行する
- mobile docs のコマンド一覧と導線を更新する

## 今回やらないこと

- pre-commit で `flutter test` を実行すること
- 通常の mobile PR で Android / iOS build を実行すること
- generated code の freshness check を CI で強制すること

## 検証

- `mobile/Makefile` の `format-check` `analyze` `test` `verify` が実行できること
- `flutter_check.yaml` が Makefile 経由の検証に揃っていること
- `ci-controller.yaml` の mobile filter に mobile 生成・公開契約の変更が含まれていること
- staged files に mobile 変更があるときだけ pre-commit が Flutter check を走らせること
