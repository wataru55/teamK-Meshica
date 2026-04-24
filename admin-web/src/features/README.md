# features

Features by packageの方針に基づき、このディレクトリには各機能ごとのパッケージを置きます。

```bash
features/
 example/
  components/
   exampleA/
      xxxContainer.tsx  # コンテナコンポーネント (ロジックに責務を持つ、UIに依存しない)
      xxxPresenter.tsx  # プレゼンターコンポーネント (UIの描画とユーザー操作のハンドリングに責務を持つs)
  hooks/  # カスタムフック
  states/  # 状態管理
  types/  # 型定義
  utils/  # (機能に閉じた) ユーティリティ関数
  index.ts
```
