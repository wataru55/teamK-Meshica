package main

import (
	"context"
	"log"
	"os"
	"time"

	dbinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/database"
	otelinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/otel"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/route"
	"github.com/getsentry/sentry-go"
	sentryecho "github.com/getsentry/sentry-go/echo" // v0.40.x for Echo v4; v0.41+ targets Echo v5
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

	if err := sentry.Init(sentry.ClientOptions{
		Dsn: os.Getenv("SENTRY_API_DSN"),
	}); err != nil {
		log.Printf("sentry initialization failed: %v", err)
	}
	defer sentry.Flush(2 * time.Second)

	e := echo.New()

	e.Use(middleware.Logger())
	e.Use(middleware.Recover())
	e.Use(sentryecho.New(sentryecho.Options{}))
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
	if err := e.Start(":8080"); err != nil {
		sentry.Flush(2 * time.Second)
		e.Logger.Fatal(err)
	}
}
