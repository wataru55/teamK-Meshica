# Design

このドキュメントは mobile アプリのデザイン基準です。

## 目的

- ログイン画面を起点に、安心感と親しみやすさのある第一印象をつくる
- 緑をブランドの軸にしつつ、冷たくなりすぎない温かい light theme を保つ
- 今後の画面追加でも、色・文字・入力欄・CTA の一貫性を保つ

## デザインの方向性

- ベースは light theme のみとする
- 背景は温かいクリーム系グラデーションで、やわらかい空気感をつくる
- 主役のブランドカラーはグリーン `#2D8C3C`
- 補助アクセントはテラコッタ系 `#C96F4A` を使い、食や会話の温度感を足す
- UI パーツは強い角を避け、`999` radius のカプセル形状を基本にする
- 文字色は黒ではなく、深いオリーブブラウン `#3F3426` を基調にする

## カラートークン

現行の `AppTheme` / `AppColorTokens.light` は以下を基準にする。

| トークン | 値 | 用途 |
| --- | --- | --- |
| `brandPrimary` | `#2D8C3C` | 主要 CTA、ブランド表現、フォーカス時の主線 |
| `onBrandPrimary` | `#F7F3E8` | 主要 CTA 上の文字色 |
| `transparent` | `#00000000` | Material や overlay で使う完全透明面 |
| `backgroundBase` | `#FBF6EE` | 画面の基準背景色 |
| `backgroundTop` | `#FDF9F2` | 画面上部グラデーション |
| `backgroundBottom` | `#F6EEDF` | 画面下部グラデーション |
| `surfaceMuted` | `#F1E7D8` | 入力欄や淡い面の背景 |
| `surfaceBorder` | `#E8D9C3` | 円形ヒーロー周辺の縁取り |
| `errorPlateSurface` | `#FFFFFF` | error state の皿イラスト面。完全な白で視認性を上げる |
| `shadowSoft` | `#000000` at 5% | チップや日付バッジのごく浅い共通シャドウ |
| `heading` | `#3F3426` | 見出し・本文の基準文字色 |
| `fieldHint` | `#7A6954` at 55% | プレースホルダー文字色 |
| `fieldIcon` | `#8D745B` | 入力欄アイコン色 |
| `accent` | `#C96F4A` | 補助アクセント、丸バッジなど |
| `onAccent` | `#FFFFFF` | accent 面の上に置く文字やアイコン |
| `heroGlow` | `#E3A06E` | 背景グロー表現 |
| `heroHaloInner` | `#F7E8CC` | ヒーロー画像内側ハロー |
| `heroHaloMiddle` | `#FCF2DF` | ヒーロー画像中間ハロー |
| `matchCtaDeep` | `#004221` | ホーム画面のマッチ開始CTAグラデーション始点 |
| `matchCtaPrimary` | `#008F45` | ホーム画面のマッチ開始CTAグラデーション中央 |
| `matchCtaAccent` | `#A3E635` | ホーム画面のマッチ開始CTA縁取りとハイライト |
| `matchRipple` | `#34D399` | ホーム画面のマッチ開始CTA周辺の波紋とグロー |
| `statusDangerSurface` | `#FFDAD6` | 警告ダイアログや危険状態アイコンの背景 |
| `statusDangerForeground` | `#BA1A1A` | 警告アイコンや危険状態の強調色 |
| `loginBackground` | `#FFF8F4` | ログイン画面の Figma 準拠背景色 |
| `loginHeading` | `#181D18` | ログイン画面の見出し・説明テキスト |
| `loginFieldFill` | `#FFF1E4` | ログイン画面のメール入力欄背景 |
| `loginFieldText` | `#3F4A3D` | ログイン画面のメール入力文字・placeholder |
| `loginFieldIcon` | `#3F4A3D` | ログイン画面のメール入力アイコン |
| `loginButton` | `#006A35` | ログイン画面の CTA 背景と入力欄 focus border |

ホーム画面の円形CTAでは、文字色・アイコン・白系の艶感も新しい直書き色を増やさず、`onBrandPrimary` や既存トークンの alpha 調整で表現する。

## 印象設計

- グリーンは「安心」「健やかさ」「落ち着き」を担当する
- クリームとベージュは、社内向けプロダクトらしい、やさしさと近さを出す
- テラコッタとアンバー系の差し色は、ランチや会話の温度感を足す
- 画面全体はナチュラルに保ち、鮮やかな色は CTA と一部アクセントに絞る

## Typography

`TextTheme` の骨格は現行方針を維持し、以下を標準とする。

| スタイル | 設定 | 主な用途 |
| --- | --- | --- |
| `titleLarge` | `30 / w900 / italic / letterSpacing -0.8` | ロゴやブランド名 |
| `headlineLarge` | `36 / w900 / letterSpacing -1 / height 1.15` | 画面の主見出し |
| `bodyLarge` | `16 / w600` | 入力値、本文、通常テキスト |
| `labelLarge` | `18 / w800` | ボタンラベルや強めの UI ラベル |

文字色は `heading` を基本とし、ブランドカラー文字はロゴや CTA など意図が明確な箇所に限定する。

## Layout And Spacing

### 横方向のマージン
- 本文コンテンツの基準 horizontal padding は `24` とする
- 画面幅が広い場合も、左右余白を保ったうえで `ConstrainedBox` により本文最大幅を制御する
- 目安として、単一カラムの通常画面は `maxWidth: 420 - 448`、フォームを含む広めの画面は `maxWidth: 720` を使い分ける

### 例外

- AppBar 相当のナビゲーション領域は本文コンテンツと別レイヤーで扱ってよい
- 戻るボタン、編集ボタン、保存ボタンなどの操作部品は、視認性とタップしやすさを優先して `12 - 16` 程度の個別 padding を許容する
- ただし、ナビゲーション領域の下に続く本文ブロックは本文基準の `24` に戻す

### Overlay Controls

- ヒーロー画像やフルブリード画像の上に置く操作ボタンは、本文コンテンツとは別レイヤーの overlay UI として扱う
- 戻る、編集などの主要操作は、写真の情報を邪魔しすぎず、かつ背景に埋もれない位置に置く
- ボタンサイズは `48` 前後の円形を基準にし、片手操作でも押しやすいタップ領域を確保する
- 背景が写真の場合は、不透明ベタ塗りではなく半透明面や blur を使い、写真の空気感を残しながらコントラストを確保する
- アイコン色は背景とのコントラストを最優先し、必要なら `onBrandPrimary` 系の明るい色を使う
- overlay ボタン同士を並べるときは、左右端からの余白と相互間隔を揃え、意図しない詰まりを避ける
- overlay UI は本文カラムの整列ルールとは切り分けるが、画面全体のトーンは既存トークン内で揃える

### レイアウトの基本形

- 縦長画面は `SafeArea` + `SingleChildScrollView` を基本とする
- 本文は `Center` + `ConstrainedBox` + `Column` の組み合わせで中央寄せにする
- 背景演出は full bleed で配置してよいが、テキスト、入力欄、カード、CTA は本文カラム内に揃える
- 主要 CTA の前後には `20 - 48` 程度の呼吸を取り、見出し、本文、入力欄が詰まりすぎないようにする

## Component Rules

### Input

- 入力欄はアプリ全体で塗りつぶしスタイルを使う
- 背景色は `surfaceMuted`
- 通常時と有効時の border は非表示
- フォーカス時のみ `brandPrimary` の border を表示する
- ヒント文字は `16 / w600`
- 入力欄は白寄りにしすぎず、背景との温度差が出すぎないようにする

#### 単一行入力

- 基本形は `TextField` + `InputDecorationTheme` を優先利用する
- 高さは `64`
- 形状は `OutlineInputBorder` + `BorderRadius.circular(999)`
- content padding は `horizontal 24 / vertical 20`
- prefix icon を置く場合は、`left 18 / right 10` の余白と `minWidth 52 / minHeight 64` を基準にする
- メールアドレス、氏名、所属などの標準入力はこのルールに寄せる

#### 複数行入力

- 自己紹介などの複数行入力も背景色と文字スタイルは単一行入力と揃える
- 形状はカプセルではなく `BorderRadius.circular(24)` を使い、テキスト量に見合う安定した面をつくる
- content padding は `horizontal 24 / vertical 20`
- `minLines` と `maxLines` を明示し、初期表示の高さを安定させる

#### ラベル

- フィールドラベルは入力欄の上に置く
- ラベルの基準は `12 / w800 / letterSpacing 1.2`
- ラベル色は `brandPrimary` を使い、入力欄本体より一段軽い情報階層にする
- ラベル位置は入力欄の外側で、本文カラムの中で揃える

### Primary Button

- 主要 CTA は `ElevatedButtonTheme` を経由して統一する
- 背景色は `brandPrimary`
- 文字色は `onBrandPrimary`
- 高さは `64`
- 角丸は `999`
- 影は使わず、押下時オーバーレイのみ `white 8%` を載せる
- ボタンは強く見せるが、毒々しくならないよう彩度は抑えめにする

#### 例外

- `matchmaking_start_page.dart` の「マッチングを開始」CTA は、画面内で最も強い主役として見せるため、標準の primary button ではなく円形ヒーロー CTA を許容する
- この CTA では `CircleBorder`、限定的なグラデーション、発光やハロー表現を使ってよい
- ただしブランドの主役色は `brandPrimary` を維持し、画面内で過剰に競合する強い装飾は増やしすぎない

## 画面への適用方針

- 背景グラデーションは、クリームから淡いベージュへ落とす
- 背景グローは夕方の光のようなアンバー寄りにする
- ヒーロー周辺のハローは白ではなく、食事の温かさを感じるアイボリー寄りにする
- error state の皿イラストは背景面より白寄りにし、外側の円にごく薄い影を足して立体感を出す
- 本文コンテンツの横方向マージンは `24` を基準に揃える
- ただし AppBar やヘッダーの戻るボタンなど、ナビゲーション部品は別 padding を許容する
- 画像上に重ねる戻るボタンや編集ボタンは、overlay UI として本文とは別レイヤーで扱う
- メール入力欄と主要 CTA は同じカプセル形状で揃え、やわらかい統一感を出す
- フォーム入力は単一行・複数行ともに `surfaceMuted` ベースの共通ルールに寄せる
- テキスト選択のカーソルと選択ハンドルは `brandPrimary`、選択範囲は `brandPrimary` の低 alpha で統一する
- ロゴや主導線はグリーンで締め、差し色は小さく使う
- 背景以外の画面に配置するコンポーネントにカラーグラデーションを適用する場合は一つまで
- `login_page.dart` のメール入力は、初回導線の軽さを優先するため、外付けラベルを省略してプレースホルダー中心の構成を許容する
- ただし見た目は単一行入力の共通ルールに寄せ、入力欄そのものの形状、色、余白は崩さない
- `home_page.dart` の円形CTAで使う透明端や白系ハイライトも、`Colors.transparent` や `Colors.white` の直書きではなく、既存トークンから alpha を調整して作る

## 実装ルール

- 画面固有の色を直接書かず、まず `AppColorTokens` へ寄せる
- `Colors.transparent` や低不透明度の黒シャドウも、再利用するならトークン化して統一する
- 共通の見た目変更は `AppTheme` で吸収し、個別 Widget での上書きを増やしすぎない
- 新しい画面を作るときも、CTA・入力欄・見出しは既存テーマを優先利用する
- AppColorTokensに色を追加する場合、DESIGN.mdのカラートークン表にも合わせて追加する
- 本文コンテンツの horizontal padding は、特別な理由がない限り `24` から外さない
- 単一行入力は `InputDecorationTheme` で吸収し、画面ごとの独自装飾を増やしすぎない
- 複数行入力やプロフィール編集系の入力は、必要なら共通 Widget 化を前提に見た目を揃える
- dark theme を追加する場合は、同じトークン名で対になる定義を増やす
