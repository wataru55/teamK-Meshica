package main

import (
	"log"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/route"
	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
)

func main() {

	// Echo setup
	e := echo.New()

	// Middleware
	e.Use(middleware.Recover())
	e.Use(middleware.CORS())

	// ALB target group health check endpoint
	e.GET("/health", func(c echo.Context) error {
		return c.NoContent(200)
	})

	// ルート登録
	route.RegisterRoutes(e)

	// サーバー起動
	log.Println("Starting server on :8080")
	e.Logger.Fatal(e.Start(":8080"))
}
