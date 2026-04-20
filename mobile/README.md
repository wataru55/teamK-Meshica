# mobile

`Meshica` の Flutter mobile アプリです。日常的な開発コマンドは `mobile/Makefile` を入口にします。

## セットアップ

```bash
make setup
```

repo root の git hook を使う場合は、一度だけ root で次を実行します。

```bash
bash scripts/install_git_hooks.sh
```

## よく使うコマンド

```bash
make run ENV=dev
make analyze
make test ENV=dev
make verify ENV=dev
make build-runner
```

## 関連ドキュメント

- `AGENTS.md`
- `ARCHITECTURE.md`
- `docs/README.md`
