package usecase

import (
	"context"
	"errors"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

var (
	ErrSubscribeMyMessageEventsListPartiesUseCaseNotConfigured = errors.New("list parties usecase is not configured")
	ErrSubscribeMyMessageEventsPollIntervalInvalid             = errors.New("poll interval must be positive")
)

type MessageEventHandler func(message *interactionmodel.Message) error

type SubscribeMyMessageEventsUseCase interface {
	Execute(ctx context.Context, userID interactionmodel.UserID, onEvent MessageEventHandler) error
}

type subscribeMyMessageEventsUseCase struct {
	listPartiesUseCase ListPartiesUseCase
	pollInterval       time.Duration
}

func NewSubscribeMyMessageEventsUseCase(
	listPartiesUseCase ListPartiesUseCase,
	pollInterval time.Duration,
) (SubscribeMyMessageEventsUseCase, error) {
	if listPartiesUseCase == nil {
		return nil, ErrSubscribeMyMessageEventsListPartiesUseCaseNotConfigured
	}
	if pollInterval <= 0 {
		return nil, ErrSubscribeMyMessageEventsPollIntervalInvalid
	}

	return &subscribeMyMessageEventsUseCase{
		listPartiesUseCase: listPartiesUseCase,
		pollInterval:       pollInterval,
	}, nil
}

func (u *subscribeMyMessageEventsUseCase) Execute(
	ctx context.Context,
	userID interactionmodel.UserID,
	onEvent MessageEventHandler,
) error {
	lastMessageIDs, err := u.loadLastMessageIDs(ctx, userID)
	if err != nil {
		return err
	}

	ticker := time.NewTicker(u.pollInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return nil
		case <-ticker.C:
			summaries, err := u.listPartiesUseCase.Execute(ctx, ListPartiesInput{
				UserID: userID,
			})
			if err != nil {
				return err
			}

			for _, summary := range summaries {
				if summary.Party == nil || summary.LastMessage == nil {
					continue
				}

				partyID := summary.Party.ID().Value()
				messageID := summary.LastMessage.ID().Value()
				if lastMessageIDs[partyID] == messageID {
					continue
				}

				lastMessageIDs[partyID] = messageID
				if err := onEvent(summary.LastMessage); err != nil {
					return err
				}
			}
		}
	}
}

func (u *subscribeMyMessageEventsUseCase) loadLastMessageIDs(
	ctx context.Context,
	userID interactionmodel.UserID,
) (map[string]string, error) {
	summaries, err := u.listPartiesUseCase.Execute(ctx, ListPartiesInput{
		UserID: userID,
	})
	if err != nil {
		return nil, err
	}

	lastMessageIDs := make(map[string]string, len(summaries))
	for _, summary := range summaries {
		if summary.Party == nil || summary.LastMessage == nil {
			continue
		}
		lastMessageIDs[summary.Party.ID().Value()] = summary.LastMessage.ID().Value()
	}
	return lastMessageIDs, nil
}
