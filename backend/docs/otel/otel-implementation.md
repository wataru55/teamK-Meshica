# OTel 実装ガイド（流用マニュアル）

このプロジェクトの OTel 実装を別の Go プロジェクトに流用するためのリファレンス。

---

## 構成ファイル一覧

| ファイル | 役割 |
|---------|------|
| `src/internal/infrastructure/otel/otel.go` | OTel SDK 初期化（TracerProvider / MeterProvider） |
| `src/otel-agent-config.yaml` | AWS OTel Collector 設定 |
| `src/cmd/main.go` | エントリポイント（OTel 起動・Echo ミドルウェア登録） |
| `src/internal/handler/user_handler.go` | HTTP ハンドラ層のトレース計装 |
| `src/internal/usecase/user_usecase.go` | ユースケース層のトレース計装 |
| `src/internal/repository/user_repository.go` | リポジトリ層（DB）のトレース計装 |
| `src/internal/infrastructure/mysql/client.go` | MySQL ドライバの自動計装（otelsql） |
| `src/docker-compose.yml` | ローカル確認用スタック（Collector + MySQL + App） |

---

## アーキテクチャ

```
[ Go App ]
    ├── otelecho ミドルウェア（HTTPスパン自動生成）
    ├── handler 層  → otel.Tracer("handler")
    ├── usecase 層  → otel.Tracer("usecase")
    └── repository 層 → otel.Tracer("repository")
            └── otelsql（SQL スパン自動生成）

    ↓ OTLP gRPC (localhost:4317)

[ AWS OTel Collector ]
    ├── receivers:  otlp (gRPC 4317 / HTTP 4318)
    ├── processors: batch
    └── exporters:  AWS X-Ray / AWS EMF / debug

    ↓

[ AWS X-Ray / CloudWatch ]
```

---

## 依存パッケージ（go.mod）

OTel バージョン: **v1.24.0**

```
go.opentelemetry.io/otel
go.opentelemetry.io/otel/sdk
go.opentelemetry.io/otel/trace
go.opentelemetry.io/otel/sdk/metric
go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc
go.opentelemetry.io/otel/exporters/otlp/otlpmetric/otlpmetricgrpc
go.opentelemetry.io/contrib/instrumentation/github.com/labstack/echo/otelecho
github.com/XSAM/otelsql
```

---

## 流用手順

### 1. SDK 初期化（`otel/otel.go` をコピー）

- 環境変数で設定を外部化している
  - `OTEL_EXPORTER_OTLP_ENDPOINT`（デフォルト: `localhost:4317`）
  - `OTEL_SERVICE_NAME`（デフォルト: `GoOtelDemoService`）
- `InitOTel(ctx)` が `shutdown func()` を返すので `main.go` で `defer shutdown()` する

```go
// main.go
shutdown, err := otel.InitOTel(ctx)
if err != nil { log.Fatal(err) }
defer shutdown()
```

### 2. Echo ミドルウェア登録（`main.go`）

```go
import "go.opentelemetry.io/contrib/instrumentation/github.com/labstack/echo/otelecho"

e := echo.New()
e.Use(otelecho.Middleware("your-service-name"))
```

### 3. 各層へのスパン追加パターン

```go
// 層ごとに tracer を作成
var tracer = otel.Tracer("handler") // "usecase" / "repository"

func (h *Handler) SomeMethod(c echo.Context) error {
    ctx, span := tracer.Start(c.Request().Context(), "Handler.SomeMethod")
    defer span.End()

    // 属性を付与
    span.SetAttributes(attribute.String("user.id", id))

    // エラーを記録
    if err != nil {
        span.RecordError(err)
        span.SetStatus(codes.Error, err.Error())
        return err
    }
    return nil
}
```

### 4. MySQL 自動計装（`mysql/client.go`）

```go
import "github.com/XSAM/otelsql"

db, err := otelsql.Open("mysql", dsn,
    otelsql.WithAttributes(semconv.DBSystemMySQL),
    otelsql.WithSpanOptions(otelsql.SpanOptions{Ping: true, RowsAffected: true}),
)
otelsql.RegisterDBStatsMetrics(db, otelsql.WithAttributes(semconv.DBSystemMySQL))
```

### 5. Collector 設定（`otel-agent-config.yaml`）

AWS バックエンドに送る場合はそのまま流用可。  
Jaeger / Prometheus など別バックエンドに変える場合は `exporters` セクションのみ変更すれば OK。

### 6. ローカル動作確認（`docker-compose.yml`）

```bash
cd src
docker compose up
```

- Go App: `http://localhost:8080`
- Collector health: `http://localhost:13133`
- Collector pprof: `http://localhost:1777`

環境変数は docker-compose.yml 内で設定済み:
```yaml
OTEL_EXPORTER_OTLP_ENDPOINT: aws-ot-collector:4317
OTEL_SERVICE_NAME: GoOtelDemoService
```

---

## 計装の粒度（このプロジェクトの設計方針）

- **3層すべてにスパンを作成**（handler / usecase / repository）
- スパン属性にはユーザー ID・メール・件数など**ビジネス文脈のある値**を付与
- エラー時は必ず `span.RecordError(err)` + `span.SetStatus(codes.Error, ...)` を呼ぶ
- DB 操作は `otelsql` で自動計装 → 手動スパン不要
