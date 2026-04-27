# otel.go 詳解 — OTel 初期化の要

対象ファイル: `src/internal/infrastructure/otel/otel.go`

このファイルは OTel SDK の「起動と終了」を一手に担う。  
アプリ全体で1回だけ呼ばれ、以降のすべての計装はここで登録した Provider を通じて動く。

---

## 全体の処理フロー

```
InitOTel(ctx)
  │
  ├─ 1. shutdown 関数を組み立てる（クリーンアップ用）
  ├─ 2. gRPC 接続を確立（Collector への通信路）
  ├─ 3. Resource を作成（サービスの「名刺」）
  ├─ 4. TracerProvider を設定（トレース担当）
  ├─ 5. Propagator を設定（サービス間 ID 伝搬担当）
  └─ 6. MeterProvider を設定（メトリクス担当）
       └─ shutdown 関数を返す
```

---

## 各ブロック詳解

### ① shutdown 関数の組み立て（L24-34）

```go
var shutdownFuncs []func(context.Context) error

shutdown := func(ctx context.Context) error {
    var err error
    for _, fn := range shutdownFuncs {
        if e := fn(ctx); e != nil {
            err = e
        }
    }
    return err
}
```

**何をしているか**  
`shutdownFuncs` はスライスで、後から `tracerProvider.Shutdown` や `meterProvider.Shutdown` を追加していく。  
`shutdown` はそれを全部回すクロージャ。

**なぜこの設計か**  
Provider が増えても `shutdownFuncs = append(...)` するだけで対応できる。  
呼び出し側（`main.go`）は `defer shutdown(ctx)` の1行だけで全リソースを安全に解放できる。

---

### ② gRPC 接続の確立（L37-48）

```go
endpoint := os.Getenv("OTEL_EXPORTER_OTLP_ENDPOINT")
if endpoint == "" {
    endpoint = "localhost:4317"
}

conn, err := grpc.DialContext(ctx, endpoint,
    grpc.WithTransportCredentials(insecure.NewCredentials()),
)
```

**何をしているか**  
OTel Collector への通信路（gRPC コネクション）を1本だけ作る。  
この `conn` を TracerExporter と MetricExporter の両方で共有する（L64, L86）。

**ポイント**
- `OTEL_EXPORTER_OTLP_ENDPOINT` で宛先を外部から差し込める → docker-compose では `aws-ot-collector:4317`、本番では実際の Collector エンドポイントを指定
- `insecure.NewCredentials()` = TLS なし。ローカル・同一ネットワーク向け。本番で外部に出す場合は `credentials.NewClientTLSFromCert(nil, "")` に変える
- ポート `4317` = OTLP/gRPC の標準ポート（`4318` は OTLP/HTTP）

**転用時の変更点**  
TLS が必要な環境では `insecure.NewCredentials()` を差し替えるだけでよい。エンドポイントは環境変数で制御できるので接続先は変更不要。

---

### ③ Resource の作成（L51-61）

```go
res, err := resource.New(ctx,
    resource.WithAttributes(
        semconv.ServiceName(getServiceName()),      // "GoOtelDemoService"
        semconv.ServiceNamespace("GoOtelDemo"),
    ),
    resource.WithHost(),     // ホスト名・OS などを自動付与
    resource.WithProcess(),  // PID・プロセス名などを自動付与
)
```

**何をしているか**  
Resource = テレメトリデータに付与される「このデータはどのサービスから来たか」の情報。  
全スパン・全メトリクスにデフォルトで添付される共通メタデータ。

**semconv（セマンティックコンベンション）とは**  
OTel が定める属性キーの標準名前集。`service.name` や `host.name` などのキー名を文字列ハードコードせず、`semconv.ServiceName(...)` のように型安全に指定できる。バックエンドツール（X-Ray, Jaeger, Honeycomb）はこの標準キーを前提に動くので、semconv に従うと自動的に可視化が整う。

**転用時の変更点**  
`ServiceName` と `ServiceNamespace` を新プロジェクト名に変えるだけでよい。  
`WithHost()` / `WithProcess()` は削除しない方が障害調査に役立つ。

---

### ④ TracerProvider の設定（L63-77）

```go
traceExporter, err := otlptracegrpc.New(ctx, otlptracegrpc.WithGRPCConn(conn))

tracerProvider := trace.NewTracerProvider(
    trace.WithBatcher(traceExporter,
        trace.WithBatchTimeout(time.Second),   // 最大1秒待ってからまとめて送信
    ),
    trace.WithResource(res),
    trace.WithSampler(trace.AlwaysSample()),   // 全リクエストをトレース
)
shutdownFuncs = append(shutdownFuncs, tracerProvider.Shutdown)
otel.SetTracerProvider(tracerProvider)         // グローバル登録
```

**何をしているか**  
スパンの生成・バッファリング・エクスポートを担う Provider を作り、グローバルに登録する。  
`otel.SetTracerProvider(...)` 後は、各層の `otel.Tracer("handler")` がこの Provider を使うようになる。

**Batcher（バッチ処理）**  
スパンを1件ずつ送信するのは非効率。Batcher が一定時間（ここでは1秒）または一定件数ごとにまとめてエクスポートする。アプリのパフォーマンスへの影響を最小化できる。

**AlwaysSample**  
全リクエストをトレース対象にする。本番高トラフィック環境では `TraceIDRatioBased(0.1)`（10%サンプリング）などに変更することでコストを削減できる。

| サンプラー | 説明 | 用途 |
|-----------|------|------|
| `AlwaysSample()` | 全リクエスト | 開発・低トラフィック本番 |
| `NeverSample()` | トレースしない | テスト時の無効化 |
| `TraceIDRatioBased(r)` | r の割合でサンプリング | 高トラフィック本番 |
| `ParentBased(...)` | 親スパンの判断に従う | マイクロサービス間の一貫性 |

---

### ⑤ Propagator の設定（L79-83）

```go
otel.SetTextMapPropagator(propagation.NewCompositeTextMapPropagator(
    propagation.TraceContext{},
    propagation.Baggage{},
))
```

**何をしているか**  
サービス間で trace_id を HTTP ヘッダー経由で受け渡すルールを設定する。

```
サービスA                          サービスB
  span 生成 (trace_id: abc123)
      ↓
  HTTPリクエスト送信
  ヘッダー: traceparent: 00-abc123-span001-01
                                     ↓
                               ヘッダーを読み取り
                               同じ trace_id で span 継続
```

**TraceContext** = W3C 標準の `traceparent` / `tracestate` ヘッダーを読み書きする  
**Baggage** = リクエストをまたいで任意のキーバリューを伝搬させる仕組み（例: user_id を全スパンに流す）

**このプロジェクトの場合**  
現状は単一サービスなので Propagator の恩恵は小さい。マイクロサービスに分割したとき、または API Gateway → Go App の構成にしたときに本領を発揮する。

---

### ⑥ MeterProvider の設定（L85-98）

```go
metricExporter, err := otlpmetricgrpc.New(ctx, otlpmetricgrpc.WithGRPCConn(conn))

meterProvider := metric.NewMeterProvider(
    metric.WithReader(metric.NewPeriodicReader(metricExporter,
        metric.WithInterval(10*time.Second),   // 10秒ごとに送信
    )),
    metric.WithResource(res),
)
shutdownFuncs = append(shutdownFuncs, meterProvider.Shutdown)
otel.SetMeterProvider(meterProvider)
```

**何をしているか**  
メトリクス（数値データ）の収集・送信を担う Provider を設定する。  
`mysql/client.go` の `otelsql.RegisterDBStatsMetrics()` はこの MeterProvider を使って DB コネクションプールの統計を定期送信する。

**PeriodicReader**  
トレースの Batcher と異なり、メトリクスはイベント駆動でなく一定間隔（ここでは10秒）でポーリングして送信する。

---

## 転用チェックリスト

```
□ ServiceName / ServiceNamespace を新プロジェクト名に変更
□ OTEL_EXPORTER_OTLP_ENDPOINT 環境変数を新 Collector に向ける
□ TLS が必要なら insecure.NewCredentials() を差し替え
□ 本番高トラフィックなら AlwaysSample() → TraceIDRatioBased(r) に変更
□ バッチ送信間隔（1秒）・メトリクス収集間隔（10秒）は要件に合わせて調整
□ main.go で defer shutdown(ctx) を忘れずに書く
```

---

## グローバル登録の仕組み（なぜ各層で import するだけで動くか）

```go
otel.SetTracerProvider(tracerProvider)  // ← グローバルシングルトンに登録
otel.SetMeterProvider(meterProvider)
```

OTel SDK はグローバルな Provider レジストリを持っている。  
`InitOTel` で一度登録すれば、以降どのパッケージからでも `otel.Tracer("xxx")` を呼ぶだけでこの Provider が使われる。  
各層（handler/usecase/repository）が `otel` パッケージを import するだけで計装できるのはこの仕組みのおかげ。

```
InitOTel() で登録
       ↓
otel グローバルレジストリ
       ↓
otel.Tracer("handler")    ← handler.go
otel.Tracer("usecase")    ← usecase.go
otel.Tracer("repository") ← repository.go
```
