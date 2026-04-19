# LoginUserIDResolver Dependency

`GetUserProfile` で使っている認証まわりの依存関係を整理したメモです。

## Class Diagram

```mermaid
classDiagram
    class UserHandler {
      -GetUserProfileUseCase getUserProfileUseCase
      -LoginUserIDResolver loginUserIDResolver
      +GetUserProfile(ctx, req)
    }

    class LoginUserIDResolver {
      <<interface>>
      +Resolve(header) string,error
    }

    class JWTVerifier {
      -secret []byte
      -issuer string
      -audience string
      +Resolve(header) string,error
      +VerifySubject(token) string,error
    }

    class StubLoginUserIDResolver {
      -loginUserID string
      +Resolve(header) string,error
    }

    class GetUserProfileUseCase {
      <<interface>>
      +Execute(ctx, userID) UserProfile,error
    }

    class RouteRegister {
      +RegisterRoutes(e)
    }

    UserHandler --> GetUserProfileUseCase : uses
    UserHandler --> LoginUserIDResolver : uses
    LoginUserIDResolver <|.. JWTVerifier : implements
    LoginUserIDResolver <|.. StubLoginUserIDResolver : implements
    RouteRegister --> UserHandler : injects
    RouteRegister --> JWTVerifier : creates
    RouteRegister --> StubLoginUserIDResolver : creates
```

## Notes

- `UserHandler` は具体実装ではなく `LoginUserIDResolver` interface に依存する
- `JWTVerifier` は本番寄りの resolver 実装
- `StubLoginUserIDResolver` はローカル開発や暫定動作確認用の resolver 実装
- `route.RegisterRoutes` が composition root として、どの resolver を注入するかを決める
