package usecase

import (
	"context"
	"fmt"
	"log/slog"
	"time"

	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

type runMatchmakingWorkerUseCase struct {
	workerRepository    matchmakingrepository.MatchWorkerRepository
	algorithmRepository matchmakingrepository.MatchmakingAlgorithmRepository
	minPartySize        int
	enableBuddyMatching bool
	lockKey             int64
	interval            time.Duration
	logger              *slog.Logger
}

func NewRunMatchmakingWorkerUseCase(
	workerRepository matchmakingrepository.MatchWorkerRepository,
	algorithmRepository matchmakingrepository.MatchmakingAlgorithmRepository,
	minPartySize int,
	enableBuddyMatching bool,
	lockKey int64,
	interval time.Duration,
	logger *slog.Logger,
) *runMatchmakingWorkerUseCase {
	return &runMatchmakingWorkerUseCase{
		workerRepository:    workerRepository,
		algorithmRepository: algorithmRepository,
		minPartySize:        minPartySize,
		enableBuddyMatching: enableBuddyMatching,
		lockKey:             lockKey,
		interval:            interval,
		logger:              logger,
	}
}

func (u *runMatchmakingWorkerUseCase) Execute(ctx context.Context) error {
	ticker := time.NewTicker(u.interval)
	defer ticker.Stop()

	for {
		if err := u.executeBatch(ctx); err != nil {
			u.logger.Error("matchmaking batch failed", "err", err)
		}

		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-ticker.C:
		}
	}
}

func (u *runMatchmakingWorkerUseCase) executeBatch(ctx context.Context) error {
	locked, err := u.workerRepository.TryAdvisoryLock(ctx, u.lockKey)
	if err != nil {
		return fmt.Errorf("try advisory lock: %w", err)
	}
	if !locked {
		return nil
	}
	defer func() {
		_ = u.workerRepository.ReleaseAdvisoryLock(ctx, u.lockKey)
	}()

	// バディマッチング有効時は、単独ユーザーとバディ参加ユーザーを分けて処理する。
	if u.enableBuddyMatching {
		return u.executeBuddyBatch(ctx)
	}

	userIDs, err := u.workerRepository.FindWaitingUserIDs(ctx)
	if err != nil {
		return fmt.Errorf("find waiting users: %w", err)
	}
	if len(userIDs) < u.minPartySize {
		return nil
	}

	parties, unmatchedUserIDs, err := u.algorithmRepository.CreateMatches(ctx, userIDs)
	if err != nil {
		return fmt.Errorf("create matches: %w", err)
	}

	if err := u.workerRepository.ApplyMatchResult(ctx, parties, unmatchedUserIDs); err != nil {
		return fmt.Errorf("apply match result: %w", err)
	}

	return nil
}

func (u *runMatchmakingWorkerUseCase) executeBuddyBatch(ctx context.Context) error {
	candidates, err := u.workerRepository.FindWaitingCandidates(ctx)
	if err != nil {
		return fmt.Errorf("find waiting candidates: %w", err)
	}
	if candidates.ParticipantCount() < u.minPartySize {
		return nil
	}

	parties, unmatchedUserIDs, unmatchedBuddyIDs, err := u.algorithmRepository.CreateMatchesWithBuddyGroups(
		ctx,
		candidates.UserIDs,
		candidates.BuddyGroups,
	)
	if err != nil {
		return fmt.Errorf("create matches with buddy groups: %w", err)
	}
	if len(unmatchedBuddyIDs) > 0 {
		u.logger.Info("buddy groups left unmatched", "unmatched_buddy_ids", unmatchedBuddyIDs)
	}

	if err := u.workerRepository.ApplyMatchResult(ctx, parties, unmatchedUserIDs); err != nil {
		return fmt.Errorf("apply match result: %w", err)
	}

	return nil
}
