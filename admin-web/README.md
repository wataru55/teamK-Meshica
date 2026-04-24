# Admin Web

Meshicaの管理画面です。

以下の機能を実装しています。

- PERMAN認証によるログイン/ログアウト
- ユーザーの検索・管理（アクティブ化・非アクティブ化）

## 使い方

```bash
mise install # 依存関係をインストール
pnpm dev  # 開発サーバーを起動
pnpm build # ビルド
pnpm start # 本番サーバーを起動
pnpm lint # 静的解析
pnpm format # コードフォーマット

# shadcn/uiを使う場合
pnpm dlx shadcn@latest add <component>  # shadcn/uiのコンポーネントを追加
```

## ディレクトリ構成

```bash
admin-web
  README.md
  AGENTS.md
  CLAUDE.md
  components.json
  next-env.d.ts
  next.config.mjs
  .mise.toml
  package.json
  pnpm-workspace.yaml
  tsconfig.json
  postcss.config.mjs
  biome.json
  .gitignore
  public/ # 公開資料 (favicon, robots.txt, sitemap.xml, etc.)
  src/
    app/ # アプリケーションのエントリーポイント
    gen/ # protoファイルから生成されたコード (Connect RPC用)
    components/  # 共通コンポーネント
    features/    # 機能ごとのパッケージ
    lib/        # 共通ライブラリ
```

## 技術スタック

- 言語: TypeScript
- 状態管理: Jotai
- フレームワーク: Next.js (App Router)
- UIフレームワーク: Tailwind CSS
- UIコンポーネント: shadcn/ui
- インターフェース: Connect RPC
- 静的解析: Biome
- 認証: PERMAN認証 (社内認証基盤)
