package main

import (
	"context"
	"log"
	"time"

	dbinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/database"
	otelinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/otel"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/route"
	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
)

func main() {
	ctx := context.Background()

	shutdownOTel, err := otelinfra.InitOTel(ctx)
	if err != nil {
		log.Fatalf("failed to initialize otel: %v", err)
	}
	defer func() {
		shutdownCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if err := shutdownOTel(shutdownCtx); err != nil {
			log.Printf("failed to shutdown otel: %v", err)
		}
	}()

	e := echo.New()

	e.Use(middleware.Logger())
	e.Use(middleware.Recover())
	e.Use(middleware.CORS())

	e.GET("/health", func(c echo.Context) error {
		return c.NoContent(200)
	})

	db, err := dbinfra.NewPostgresDBFromEnv(ctx)
	if err != nil {
		log.Fatalf("failed to connect postgres: %v", err)
	}
	defer db.Close()

	route.RegisterRoutes(e, db)

	log.Println("Starting API server on :8080")
	e.Logger.Fatal(e.Start(":8080"))
}
