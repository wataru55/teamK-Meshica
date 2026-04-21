package main

import (
	"context"
	"log"

	dbinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/database"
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

	db, err := dbinfra.NewPostgresDBFromEnv(context.Background())
	if err != nil {
		log.Fatalf("failed to connect postgres: %v", err)
	}
	defer db.Close()

	// ルート登録
	route.RegisterRoutes(e, db)

	// サーバー起動
	log.Println("Starting server on :8080")
	e.Logger.Fatal(e.Start(":8080"))
}
