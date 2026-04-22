# ml/ARCHITECTURE.md

`ml/` は、共有 docs と複数のサブプロジェクトで構成する領域です。

## 役割

- マッチメイキングや将来の推薦ロジックを実装する
- 評価指標、特徴量、fallback、bias/safety を文書化する
- `backend` とは公開契約でのみつながる

## 構成

```text
ml/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  match-maker/
  destination-recommender/
```

## サブプロジェクトの読み方

- まず `ml/AGENTS.md` と `ml/ARCHITECTURE.md` を読む
- 次に `ml/docs/README.md` を読む
- その後で対象サブプロジェクトの `AGENTS.md` または `README.md` を読む
- 期待した入口文書が無ければ、黙って補完せず不整合として報告する

## 境界

- `backend` の undocumented な内部実装に依存しない
- 契約変更が必要なら、まず docs に記録する
- 単一領域タスクでは `ml/` 配下だけを編集する
