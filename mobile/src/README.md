# mobile src

このディレクトリは旧構成の名残です。
Flutter の実装コードは `mobile/lib/`、テストコードは `mobile/test/` を正とします。
新規の実装や docs からの参照先として `mobile/src/` は使いません。

## 現在の正しい入口

```text
mobile/
  lib/
  test/
```

- 実装配置は `mobile/ARCHITECTURE.md` と `mobile/docs/directory_structure.md` を参照する
- task の入口は `mobile/AGENTS.md` を参照する
- `src/` 配下へ新規コードは追加しない
