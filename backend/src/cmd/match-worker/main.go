package main

import (
	"context"
	"log"
	"log/slog"
	"os"
	"os/signal"
	"syscall"
	"time"

	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	dbinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/database"
	matchmakinginfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/matchmaking"
	mlinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/ml"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/getsentry/sentry-go"
)

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	if err := sentry.Init(sentry.ClientOptions{
		Dsn: os.Getenv("SENTRY_MATCH_WORKER_DSN"),
	}); err != nil {
		log.Fatalf("sentry.Init: %s", err)
	}
	defer sentry.Flush(2 * time.Second)

	cfg, err := mlinfra.LoadWorkerConfigFromEnv()
	if err != nil {
		slog.Error("failed to load worker config", "err", err)
		os.Exit(1)
	}

	db, err := dbinfra.NewPostgresDBFromEnv(ctx)
	if err != nil {
		slog.Error("failed to connect postgres", "err", err)
		os.Exit(1)
	}
	defer db.Close()

	postgresMatchmakingRepository := matchmakinginfra.NewPostgresMatchmakingRepository(db)
	var workerRepository matchmakingrepository.MatchWorkerRepository = matchmakinginfra.NewPostgresMatchWorkerRepository(db)
	matchmakingCache, err := matchmakinginfra.NewMatchmakingCacheFromEnv(ctx)
	if err != nil {
		slog.Error("failed to create matchmaking cache", "err", err)
		os.Exit(1)
	}
	if matchmakingCache != nil {
		defer matchmakingCache.Close()
		workerRepository = matchmakinginfra.NewCachedMatchWorkerRepository(
			workerRepository,
			postgresMatchmakingRepository,
			matchmakingCache,
		)
	}

	algorithmRepository, err := mlinfra.NewGRPCMatchmakingAlgorithmRepository(cfg.MLEndpoint)
	if err != nil {
		slog.Error("failed to create ml client", "err", err)
		os.Exit(1)
	}
	defer algorithmRepository.Close()

	workerUseCase := usecase.NewRunMatchmakingWorkerUseCase(
		workerRepository,
		algorithmRepository,
		cfg.MinPartySize,
		cfg.EnableBuddyMatching,
		cfg.LockKey,
		cfg.Interval,
		slog.Default(),
	)

	slog.Info(
		"starting match worker",
		"interval", cfg.Interval.String(),
		"ml_endpoint", cfg.MLEndpoint,
		"enable_buddy_matching", cfg.EnableBuddyMatching,
	)

	if err := workerUseCase.Execute(ctx); err != nil && err != context.Canceled {
		slog.Error("match worker stopped with error", "err", err)
		sentry.CaptureException(err)
		sentry.Flush(2 * time.Second)
		os.Exit(1)
	}
}
