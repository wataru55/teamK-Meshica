package ml

import (
	"fmt"
	"os"
	"strconv"
	"time"
)

const (
	defaultWorkerInterval           = 10 * time.Second
	defaultMinPartySize             = 3
	defaultLockKey            int64 = 260421
	defaultMLEndpoint               = "python:50051"
	enableBuddyMatchingWorker       = false
)

type WorkerConfig struct {
	Interval            time.Duration
	MinPartySize        int
	LockKey             int64
	MLEndpoint          string
	EnableBuddyMatching bool
}

func LoadWorkerConfigFromEnv() (WorkerConfig, error) {
	interval := defaultWorkerInterval
	if raw := os.Getenv("MATCH_WORKER_INTERVAL"); raw != "" {
		parsed, err := time.ParseDuration(raw)
		if err != nil {
			return WorkerConfig{}, fmt.Errorf("parse MATCH_WORKER_INTERVAL: %w", err)
		}
		interval = parsed
	}

	minPartySize := defaultMinPartySize
	if raw := os.Getenv("MATCH_MIN_PARTY_SIZE"); raw != "" {
		parsed, err := strconv.Atoi(raw)
		if err != nil {
			return WorkerConfig{}, fmt.Errorf("parse MATCH_MIN_PARTY_SIZE: %w", err)
		}
		minPartySize = parsed
	}

	lockKey := defaultLockKey
	if raw := os.Getenv("MATCHMAKING_BATCH_LOCK_ID"); raw != "" {
		parsed, err := strconv.ParseInt(raw, 10, 64)
		if err != nil {
			return WorkerConfig{}, fmt.Errorf("parse MATCHMAKING_BATCH_LOCK_ID: %w", err)
		}
		lockKey = parsed
	}

	mlEndpoint := os.Getenv("MATCHMAKING_ML_ENDPOINT")
	if mlEndpoint == "" {
		mlEndpoint = defaultMLEndpoint
	}

	return WorkerConfig{
		Interval:            interval,
		MinPartySize:        minPartySize,
		LockKey:             lockKey,
		MLEndpoint:          mlEndpoint,
		EnableBuddyMatching: enableBuddyMatchingWorker,
	}, nil
}
