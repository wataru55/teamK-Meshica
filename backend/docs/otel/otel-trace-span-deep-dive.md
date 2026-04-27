# OTel コード詳解: 構造化イベント・ID管理・トレース/スパン関係

---

## 1. 構造化イベントはどれか

`observability-otel.md` では「構造化イベント = リクエスト中に発生したすべての記録をキーバリューで保持したもの」と学んだ。  
このコードでは **スパン（span）が構造化イベントそのもの**。

スパンは `tracer.Start()` で開始した瞬間、OTel SDK がインメモリのマップを確保する。  
`span.SetAttributes()` や `span.RecordError()` でキーバリューを書き込み、`span.End()` で確定・エクスポートされる。

```go
// user_handler.go:27-38
ctx, span := tracer.Start(ctx, "UserHandler.GetUsers")
defer span.End()                                        // ← ここで確定・送信

span.SetAttributes(attribute.Int("response.user_count", len(users)))  // キーバリュー追加
span.RecordError(err)                                                   // エラーもキーバリュー
```

各層が持つ構造化イベント（スパン）の属性一覧:

| 層 | スパン名 | 付与される属性（キー） |
|----|---------|----------------------|
| handler | `UserHandler.GetUsers` | `response.user_count` |
| handler | `UserHandler.GetUser` | `user.id` |
| handler | `UserHandler.CreateUser` | `user.email`, `user.name`, `user.id` |
| handler | `UserHandler.DeleteUser` | `user.id` |
| usecase | `UserUsecase.GetAllUsers` | `user.count` |
| usecase | `UserUsecase.GetUserByID` | `user.id` |
| usecase | `UserUsecase.CreateUser` | `user.email`, `user.name`, `user.id` |
| usecase | `UserUsecase.DeleteUser` | `user.id` |
| repository | `UserRepository.FindAll` | `db.operation`(SELECT), `db.result_count` |
| repository | `UserRepository.FindByID` | `db.operation`(SELECT), `user.id` |
| repository | `UserRepository.Create` | `db.operation`(INSERT), `user.email`, `user.id` |
| repository | `UserRepository.Delete` | `db.operation`(DELETE), `user.id` |

> **ポイント**: 学習メモの「空のマップを初期化し、キーバリューで保持する」が、そのままコード上の span + SetAttributes に対応している。

---

## 2. trace_id / span_id はどこで設定されるか

**結論: 開発者は一切設定しない。OTel SDK が自動生成する。**

### trace_id の生成箇所

`main.go:60` の `otelecho.Middleware` がリクエストを受け取った瞬間に生成する。

```go
// main.go:60
e.Use(otelecho.Middleware("GoOtelDemoService"))
//    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
//    HTTPリクエストを受信するたびに、新しい trace_id を生成し
//    ルートスパンを作成してコンテキストに埋め込む
```

ただし、HTTPリクエストのヘッダーに `traceparent` が含まれていた場合（上流サービスからの伝搬）は、**そのヘッダーから trace_id を引き継ぐ**。これが `otel.go:80-83` の Propagator の役割。

```go
// otel.go:80-83
otel.SetTextMapPropagator(propagation.NewCompositeTextMapPropagator(
    propagation.TraceContext{},  // ← W3C Trace Context ヘッダーを読み書きする
    propagation.Baggage{},
))
```

### span_id の生成箇所

`tracer.Start()` を呼ぶたびに SDK が自動生成する。

```go
// handler/user_handler.go:27
ctx, span := tracer.Start(ctx, "UserHandler.GetUsers")
//           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
//           この瞬間に新しい span_id が生成される
//           ctx に埋まっている親スパンの span_id を parent_id として自動的に参照する
```

### parent_id の設定箇所

`tracer.Start(ctx, ...)` に渡す `ctx` の中に親スパンが入っていれば、SDK が自動で `parent_id` を設定する。  
開発者がやることは「`ctx` を次の層に渡す」だけ。

```go
// handler 層 → usecase 層への伝搬
users, err := h.userUsecase.GetAllUsers(ctx)  // ← このctxの中に handler スパンが入っている
//                                      ^^^
//                                      usecase 側で tracer.Start(ctx,...) すると
//                                      handler スパンが自動的に parent になる
```

---

## 3. トレースとスパンの具体的な関係

`GET /api/v1/users` を例にとると、1リクエストで以下のスパンツリーが生成される。

```
trace_id: abc123 (全スパン共通)
│
├── [ルートスパン] otelecho: GET /api/v1/users    span_id: 0001  parent_id: なし
│     ↓ ctxを引き渡す
├── [handler]     UserHandler.GetUsers             span_id: 0002  parent_id: 0001
│     ↓ ctxを引き渡す
├── [usecase]     UserUsecase.GetAllUsers           span_id: 0003  parent_id: 0002
│     ↓ ctxを引き渡す
├── [repository]  UserRepository.FindAll            span_id: 0004  parent_id: 0003
│     ↓ db.QueryContext(ctx, ...) に渡す
└── [otelsql]     SELECT users (自動生成)           span_id: 0005  parent_id: 0004
```

### ctx が「接着剤」になっている

OTel のスパン連鎖は Go の `context.Context` を通じて実現される。

```
tracer.Start(ctx, "A")  →  新スパン A を作成し、Aを埋めた ctx' を返す
tracer.Start(ctx', "B") →  ctx' からAを読み取り、BのparentをAにセットする
```

コード上ではこれが3層にわたって行われている:

```go
// 1. handler が ctx にスパンを埋める
ctx, span := tracer.Start(ctx, "UserHandler.GetUsers")
// 2. usecase に ctx を渡す
users, err := h.userUsecase.GetAllUsers(ctx)

// --- usecase 内 ---
// 3. ctx から handler スパンを読み、自動的に parent にする
ctx, span := tracer.Start(ctx, "UserUsecase.GetAllUsers")
// 4. repository に ctx を渡す
users, err := u.userRepo.FindAll(ctx)

// --- repository 内 ---
// 5. ctx から usecase スパンを読み、自動的に parent にする
ctx, span := tracer.Start(ctx, "UserRepository.FindAll")
// 6. otelsql に ctx を渡す (db.QueryContext)
rows, err := r.db.QueryContext(ctx, "SELECT ...")
// otelsql が自動でさらにスパンを追加する
```

### ウォーターフォールで見ると

```
|-- GET /api/v1/users ----------------------------------|  (otelecho)
    |-- UserHandler.GetUsers -----------------------|
        |-- UserUsecase.GetAllUsers --------------|
            |-- UserRepository.FindAll --------|
                |-- SELECT users ----------|     (otelsql)
```

- **同じ trace_id** = 1リクエストの全処理をひとまとまりで追跡できる
- **parent_id チェーン** = どの関数がどの関数から呼ばれたかを復元できる
- **duration** = 各スパンの開始〜終了時間から、ボトルネックがどの層かを特定できる

---

## まとめ

| 疑問 | 答え |
|------|------|
| 構造化イベントはどれ？ | 各 `tracer.Start()` で生成されるスパン。`SetAttributes()` で任意のキーバリューを付与できる |
| trace_id はどこで設定？ | `otelecho` ミドルウェアがリクエスト受信時に自動生成（上流からヘッダーで伝搬された場合は引き継ぎ） |
| span_id はどこで設定？ | `tracer.Start()` のたびに SDK が自動生成 |
| parent_id はどこで設定？ | `tracer.Start(ctx, ...)` に渡す ctx の中身から SDK が自動で設定 |
| トレースとスパンの関係 | トレース = 同一 trace_id を持つスパンの集合。スパン = 1つの作業単位。ctx 経由で parent_id が連鎖し、ツリー構造を形成する |
