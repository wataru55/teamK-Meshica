# エラーハンドリング

Dart 言語としての catch の書き方ルールは `dart_coding_rule.md` を参照。
本ドキュメントはアプリ設計としてのレイヤ別エラー処理方針と想定例外型を定義する。

## 基本方針

- **API エラーハンドリング:** API エラーは必ず **Repository レイヤー** で処理し、Domain / Presentation に生の外部例外を漏らさない。
- Repository は失敗を Domain 空間の例外（後述）に変換して throw する。
- UseCase は必要な業務判断だけを行い、想定外例外は `rethrow` で上位に委ねる。
- Controller は `AsyncValue.error` で State に表現するか、`ActionProvider` 経由で UI ハンドリングに委ねる。
- View は例外を直接 `catch` しない。`AsyncValue` または `handleAsyncValue` 経由で扱う。

## レイヤ別の責務

### Repository レイヤー

- ApiService から受け取った外部例外（ネットワーク、HTTP ステータス、Connect エラー等）を Domain 例外に変換する。
- 変換できない未知例外は生で throw せず `UnknownDomainException` などにラップする（SDK 例外を Domain に漏らさない）。

> TODO(未実装, mobile 担当): 外部例外から Domain 例外への変換マップを追加する。

### UseCase レイヤー

- 業務判断に関わる例外のみ `on` 句で明示的に扱う。
- それ以外は `rethrow` して Controller に伝搬する。
- 呼び出し元が区別すべき失敗が複数あるなら、Domain 例外の種類で表現する。

> TODO(未実装, mobile 担当): 具体例を追加する。

### Controller / Presentation レイヤー

- `AsyncNotifier` で扱う場合は `AsyncValue.guard` を基本にする。
- 一過性アクションは `<動詞>ActionProvider` + `ref.handleAsyncValue` で扱う（詳細は `dart_coding_rule.md`）。
- エラー表示の UI は、ダイアログ / スナックバー / インライン表示のいずれかに統一する。

> TODO(未実装, mobile 担当): エラー UI の選定と共通コンポーネントを定める。

## 想定例外型（骨格）

`lib/core/exception/` 配下に集約する想定。

| 例外型 | 用途 |
| --- | --- |
| `NetworkException` | 通信失敗（接続不可、タイムアウト） |
| `AuthException` | 認証失敗、セッション切れ |
| `PermissionException` | 権限不足 |
| `NotFoundException` | 要求リソースが存在しない |
| `ValidationException` | サーバ側バリデーション失敗 |
| `DomainException` | 業務ルール違反（マッチ不成立等） |
| `UnknownDomainException` | 上記のいずれにも当てはまらない未分類失敗 |

> TODO(未実装, mobile 担当): 各例外の発生源・必須フィールド（message, cause, stackTrace）・UI での扱いを埋める。

## 実装例

> TODO(未実装, mobile 担当): Repository / UseCase / Controller / View の最小サンプルを追加する。
