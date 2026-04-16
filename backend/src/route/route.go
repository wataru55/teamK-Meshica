package route

import (
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/hello/v1/hellov1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/labstack/echo/v4"
)

func RegisterRoutes(e *echo.Echo) {

	// Greet Service
	greetUseCase := usecase.NewGreetUseCase()
	greetHandler := handler.NewGreetHandler(greetUseCase)
	greetPath, greetConnectHandler := hellov1connect.NewHelloServiceHandler(greetHandler)
	e.Any(greetPath+"*", echo.WrapHandler(greetConnectHandler))

}
