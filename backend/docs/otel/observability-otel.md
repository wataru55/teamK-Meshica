# Observability & OpenTelemetry

## オブザーバビリティとは

> システムがどのような状態になっても、それがどんなに斬新で奇妙でも、どれだけ理解し説明できるかを示す尺度

- アプリの内部状態を、**コードを改修せずに**理解できること
- 「未知の未知」を教えてくれる
- 従来のモニタリングでは不十分なほど現代のシステムは複雑

### 重要な概念

| 概念 | 説明 |
|------|------|
| 高カーディナリティ | 列がユニークな値を大きな割合で含む状態。デバッグに有効 |
| 高ディメンション | 多軸でデータを切り出せる状態。根本原因の特定に有効 |

---

## 基礎: 構造化イベント

**イベント** = あるリクエストがサービスとやり取りしている間に発生したすべての記録

- 空のマップを初期化し、キーバリューでコンテキストを保持する
- データは**構造化**されている必要がある（非構造化ログは避ける）
- リクエストが終了・エラーを返す際に、実行時間・レスポンスコード・エラーメッセージ等を付与する

```json
{
  "authority": "10.0.0.3:63349",
  "duration_ms": 123,
  "level": "info",
  "msg": "Served HTTP request",
  "path": "/super/slow/server",
  "port": 80,
  "service_name": "slowsvc",
  "status": 200,
  "time": "2019-08-22T11:57:03-07:00",
  "trace.trace_id": "eafdf3123",
  "user": "foo"
}
```

> オブザーバビリティの基礎となる構成要素は、**任意の幅を持つ構造化イベント**である。

---

## メトリクスとは

- システム状態を表すために収集されたスカラー値
- 数値をグループ化・集計できる
- 従来のモニタリングの基礎（オブザーバビリティの補完として使う）

---

## 分散トレース

一つのリクエストが複数のサービスを経由する過程を追跡する仕組み。

### トレースの必須データ（5つ）

| フィールド | 説明 |
|-----------|------|
| `trace_id` | トレース全体の一意ID。ルートスパンが生成し、全スパンに伝搬 |
| `span_id` | 個々のスパンの一意ID |
| `parent_id` | 親スパンのID（ルートスパンは持たない） |
| `timestamp` | スパン開始時刻 |
| `duration` | スパンの所要時間 |

### 推奨フィールド

- `service_name`
- `span_name`

### 可視化

ウォーターフォール形式で表示するのが一般的。各スパンが開始時刻・継続時間を持つブロックとして表示される。

- **ルートスパン**: トレースの最上位スパン
- **スパン**: トレース内の個々の作業単位

---

## OpenTelemetry (OTel)

ベンダーロックイン問題を解決するために登場した標準仕様。  
トレース・メトリクス・ログのテレメトリデータをキャプチャし、任意のバックエンドへ送信できる。

### 構成要素

| コンポーネント | 役割 |
|--------------|------|
| **SDK** | OTelの具体実装。状態追跡・データのバッチ処理・送信を担う |
| **トレーサー** | SDK内コンポーネント。プロセス内のアクティブスパンを追跡し、完了時にスパンを終了させる |
| **エクスポーター** | SDKプラグイン。インメモリオブジェクトを宛先フォーマットに変換してCollectorへ送信 |
| **コレクター** | スタンドアローンのバイナリ（プロキシ/サイドカー）。テレメトリを受信・処理し、一つ以上の宛先へ送信 |

---

## Go での計装

Goは型安全性・コンパイル時制約から、**明示的にミドルウェアを設定**する必要がある（自動計装エージェントは使えない）。

### HTTPミドルウェア (`otelhttp`)

```go
import "go.opentelemetry.io/contrib/instrumentation/net/http/otelhttp"

mux.Handle("/route",
    otelhttp.NewHandler(
        otelhttp.WithRouteTag("/route", http.HandlerFunc(h)),
        "handler_span_name",
    ),
)
```

### TracerProvider + OTLPエクスポーター設定

```go
driver := otlpgrpc.NewClient(
    otlpgrpc.WithTLSCredentials(credentials.NewClientTLSFromCert(nil, "")),
    otlpgrpc.WithEndpoint("my.backend.com:443"),
)
otExporter, err := otlp.New(ctx, driver)

tp := sdktrace.NewTracerProvider(
    sdktrace.WithSampler(sdktrace.AlwaysSample()),
    sdktrace.WithResource(resource.NewWithAttributes(
        semconv.SchemaURL,
        semconv.ServiceNameKey.String(serviceName),
    )),
    sdktrace.WithBatcher(otExporter),
)
```

### データフロー

```
計装サービス → OTel Exporter → OTel Collector → バックエンド (Jaeger / Honeycomb 等)
```

---

## まとめ

- オブザーバビリティ = 各関数の実行データを、**リクエスト単位の1つのワイドイベント**にまとめることで実現
- OTelデータモデルは、スパンが終了とマークされるまで処理中のスパンをメモリに保持する
- OTelにより特定ベンダーに依存せず、テレメトリを標準的に収集・送信できる
