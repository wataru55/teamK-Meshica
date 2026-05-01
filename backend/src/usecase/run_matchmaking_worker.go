package usecase

import (
	"context"
	"errors"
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
	u.logger.Info("waiting users found", "count", len(userIDs), "user_ids", userIDs)
	if len(userIDs) < u.minPartySize {
		return nil
	}

	parties, unmatchedUserIDs, err := u.algorithmRepository.CreateMatches(ctx, userIDs)
	if err != nil {
		return fmt.Errorf("create matches: %w", err)
	}
	u.logger.Info(
		"matchmaking algorithm returned",
		"parties", len(parties),
		"parties_user_ids", matchedPartyUserIDs(parties),
		"unmatched_user_ids", unmatchedUserIDs,
	)

	if err := u.workerRepository.ApplyMatchResult(ctx, parties, unmatchedUserIDs); err != nil {
		return fmt.Errorf("apply match result parties=%v unmatched_user_ids=%v: %w", matchedPartyUserIDs(parties), unmatchedUserIDs, err)
	}

	return nil
}

func (u *runMatchmakingWorkerUseCase) executeBuddyBatch(ctx context.Context) error {
	batches, err := u.workerRepository.FindWaitingCandidates(ctx)
	if err != nil {
		return fmt.Errorf("find waiting candidates: %w", err)
	}

	var batchErrors []error
	for _, batch := range batches {
		candidates := batch.Candidates
		u.logger.Info(
			"waiting candidates found",
			"organization_id", batch.OrganizationID,
			"user_count", len(candidates.UserIDs),
			"buddy_group_count", len(candidates.BuddyGroups),
			"participant_count", candidates.ParticipantCount(),
			"user_ids", candidates.UserIDs,
			"buddy_groups", candidates.BuddyGroups,
		)
		if candidates.ParticipantCount() < u.minPartySize {
			continue
		}

		parties, unmatchedUserIDs, unmatchedBuddyIDs, err := u.algorithmRepository.CreateMatchesWithBuddyGroups(
			ctx,
			candidates.UserIDs,
			candidates.BuddyGroups,
		)
		if err != nil {
			batchErrors = append(batchErrors, fmt.Errorf("organization_id=%s create matches with buddy groups: %w", batch.OrganizationID, err))
			continue
		}
		u.logger.Info(
			"buddy matchmaking algorithm returned",
			"organization_id", batch.OrganizationID,
			"parties", len(parties),
			"parties_user_ids", matchedPartyUserIDs(parties),
			"unmatched_user_ids", unmatchedUserIDs,
			"unmatched_buddy_ids", unmatchedBuddyIDs,
		)
		if len(unmatchedBuddyIDs) > 0 {
			u.logger.Info(
				"buddy groups left unmatched",
				"organization_id", batch.OrganizationID,
				"unmatched_buddy_ids", unmatchedBuddyIDs,
			)
		}

		if err := u.workerRepository.ApplyMatchResult(ctx, parties, unmatchedUserIDs); err != nil {
			batchErrors = append(batchErrors, fmt.Errorf(
				"organization_id=%s apply match result parties=%v unmatched_user_ids=%v: %w",
				batch.OrganizationID,
				matchedPartyUserIDs(parties),
				unmatchedUserIDs,
				err,
			))
			continue
		}
	}

	if len(batchErrors) > 0 {
		return errors.Join(batchErrors...)
	}

	return nil
}

func matchedPartyUserIDs(parties []matchmakingrepository.MatchedParty) [][]string {
	userIDs := make([][]string, 0, len(parties))
	for _, party := range parties {
		copied := append([]string(nil), party.UserIDs...)
		userIDs = append(userIDs, copied)
	}
	return userIDs
}
