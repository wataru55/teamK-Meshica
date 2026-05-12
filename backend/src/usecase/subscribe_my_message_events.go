package usecase

import (
	"context"
	"errors"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var (
	ErrSubscribeMyMessageEventsListPartiesUseCaseNotConfigured = errors.New("list parties usecase is not configured")
	ErrSubscribeMyMessageEventsPollIntervalInvalid             = errors.New("poll interval must be positive")
)

var subscribeMyMessageEventsTracer = otel.Tracer("backend/src/usecase/subscribe_my_message_events")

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
) (err error) {
	ctx, span := subscribeMyMessageEventsTracer.Start(ctx, "SubscribeMyMessageEventsUseCase.Execute")
	defer func() {
		if err != nil {
			recordSubscribeMyMessageEventsUseCaseError(span, err)
		}
		span.End()
	}()
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	lastMessageIDs, err := u.loadLastMessageIDs(ctx, userID)
	if err != nil {
		return err
	}
	span.SetAttributes(attribute.Int("meshica.initial_party_count", len(lastMessageIDs)))

	ticker := time.NewTicker(u.pollInterval)
	defer ticker.Stop()

	eventCount := 0
	for {
		select {
		case <-ctx.Done():
			span.SetAttributes(
				attribute.String("meshica.stream_outcome", "client_closed"),
				attribute.Int("meshica.message_event_count", eventCount),
			)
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
				eventCount++
				span.AddEvent(
					"interaction.message_event_detected",
					trace.WithAttributes(
						attribute.String("meshica.party_id", partyID),
						attribute.String("meshica.message_id", messageID),
					),
				)
			}
		}
	}
}

func recordSubscribeMyMessageEventsUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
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
