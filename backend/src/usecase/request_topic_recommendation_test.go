package usecase

import (
	"context"
	"errors"
	"testing"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

func TestRequestTopicRecommendationUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("reserves request, generates topics, and records success", func(t *testing.T) {
		t.Parallel()

		repository := &stubRequestTopicRecommendationRepository{}
		generator := &stubTopicGenerator{
			topics: []interactionmodel.GeneratedTopic{
				mustUsecaseGeneratedTopic(t, 1, "最近ハマっているランチ"),
				mustUsecaseGeneratedTopic(t, 2, "週末に行ってみたい場所"),
				mustUsecaseGeneratedTopic(t, 3, "最近知って便利だったツール"),
			},
		}
		notifier := &stubTopicRecommendationNotifier{}
		useCase := mustRequestTopicRecommendationUseCase(
			t,
			stubRequestTopicRecommendationPartyRepository{
				party: mustUsecasePartyWithUsers(t, "party-1", "user-1"),
			},
			repository,
			stubTopicRecommendationIDGenerator{
				id: interactionmodel.NewTopicRecommendationRequestID("request-1"),
			},
			generator,
			notifier,
		)

		var statuses []RequestTopicRecommendationStatus
		err := useCase.Execute(
			context.Background(),
			RequestTopicRecommendationInput{
				PartyID:     interactionmodel.NewPartyID("party-1"),
				RequesterID: interactionmodel.NewUserID("user-1"),
			},
			func(status RequestTopicRecommendationStatus) error {
				statuses = append(statuses, status)
				return nil
			},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		assertTopicRecommendationStatuses(t, statuses,
			RequestTopicRecommendationStatusInProgress,
			RequestTopicRecommendationStatusSucceeded,
		)
		assertTopicRecommendationNotificationStatuses(t, notifier.notifications,
			RequestTopicRecommendationStatusInProgress,
			RequestTopicRecommendationStatusSucceeded,
		)
		if !generator.called {
			t.Fatal("expected topic generator to be called")
		}
		if generator.input.TopicCount != interactionmodel.PartyTopicRecommendationTopicCount {
			t.Fatalf("expected topic count %d, got %d", interactionmodel.PartyTopicRecommendationTopicCount, generator.input.TopicCount)
		}
		if got := len(repository.saved); got != 2 {
			t.Fatalf("expected repository save count %d, got %d", 2, got)
		}
		requests := repository.saved[1].Requests()
		if got := len(requests); got != 1 {
			t.Fatalf("expected request count %d, got %d", 1, got)
		}
		if got := requests[0].Status().Value(); got != interactionmodel.TopicRecommendationRequestStatusSucceeded {
			t.Fatalf("expected request status %q, got %q", interactionmodel.TopicRecommendationRequestStatusSucceeded, got)
		}
		if got := requests[0].ProposedTopicCount(); got != interactionmodel.PartyTopicRecommendationTopicCount {
			t.Fatalf("expected proposed topic count %d, got %d", interactionmodel.PartyTopicRecommendationTopicCount, got)
		}
		if got := notifier.notifications[1].Topics.Count(); got != interactionmodel.PartyTopicRecommendationTopicCount {
			t.Fatalf("expected notification topic count %d, got %d", interactionmodel.PartyTopicRecommendationTopicCount, got)
		}
	})

	t.Run("returns rate limited status without saving or calling generator", func(t *testing.T) {
		t.Parallel()

		recommendation := mustUsecasePartyTopicRecommendation(t, []interactionmodel.PartyTopicRecommendationRequest{
			mustUsecasePartyTopicRecommendationRequest(
				t,
				"request-1",
				"user-1",
				time.Now().UnixMilli(),
				interactionmodel.TopicRecommendationRequestStatusFailed,
				0,
			),
		})
		repository := &stubRequestTopicRecommendationRepository{recommendation: &recommendation}
		generator := &stubTopicGenerator{}
		notifier := &stubTopicRecommendationNotifier{}
		useCase := mustRequestTopicRecommendationUseCase(
			t,
			stubRequestTopicRecommendationPartyRepository{
				party: mustUsecasePartyWithUsers(t, "party-1", "user-1"),
			},
			repository,
			stubTopicRecommendationIDGenerator{
				id: interactionmodel.NewTopicRecommendationRequestID("request-2"),
			},
			generator,
			notifier,
		)

		var statuses []RequestTopicRecommendationStatus
		err := useCase.Execute(
			context.Background(),
			RequestTopicRecommendationInput{
				PartyID:     interactionmodel.NewPartyID("party-1"),
				RequesterID: interactionmodel.NewUserID("user-1"),
			},
			func(status RequestTopicRecommendationStatus) error {
				statuses = append(statuses, status)
				return nil
			},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		assertTopicRecommendationStatuses(t, statuses,
			RequestTopicRecommendationStatusInProgress,
			RequestTopicRecommendationStatusRateLimited,
		)
		assertTopicRecommendationNotificationStatuses(t, notifier.notifications,
			RequestTopicRecommendationStatusRateLimited,
		)
		if generator.called {
			t.Fatal("expected topic generator not to be called")
		}
		if got := len(repository.saved); got != 0 {
			t.Fatalf("expected repository save count %d, got %d", 0, got)
		}
	})

	t.Run("records failure when generator response has invalid topic count", func(t *testing.T) {
		t.Parallel()

		repository := &stubRequestTopicRecommendationRepository{}
		notifier := &stubTopicRecommendationNotifier{}
		useCase := mustRequestTopicRecommendationUseCase(
			t,
			stubRequestTopicRecommendationPartyRepository{
				party: mustUsecasePartyWithUsers(t, "party-1", "user-1"),
			},
			repository,
			stubTopicRecommendationIDGenerator{
				id: interactionmodel.NewTopicRecommendationRequestID("request-1"),
			},
			&stubTopicGenerator{
				topics: []interactionmodel.GeneratedTopic{
					mustUsecaseGeneratedTopic(t, 1, "最近ハマっているランチ"),
					mustUsecaseGeneratedTopic(t, 2, "週末に行ってみたい場所"),
				},
			},
			notifier,
		)

		var statuses []RequestTopicRecommendationStatus
		err := useCase.Execute(
			context.Background(),
			RequestTopicRecommendationInput{
				PartyID:     interactionmodel.NewPartyID("party-1"),
				RequesterID: interactionmodel.NewUserID("user-1"),
			},
			func(status RequestTopicRecommendationStatus) error {
				statuses = append(statuses, status)
				return nil
			},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		assertTopicRecommendationStatuses(t, statuses,
			RequestTopicRecommendationStatusInProgress,
			RequestTopicRecommendationStatusFailed,
		)
		assertTopicRecommendationNotificationStatuses(t, notifier.notifications,
			RequestTopicRecommendationStatusInProgress,
			RequestTopicRecommendationStatusFailed,
		)
		if got := len(repository.saved); got != 2 {
			t.Fatalf("expected repository save count %d, got %d", 2, got)
		}
		requests := repository.saved[1].Requests()
		if got := requests[0].Status().Value(); got != interactionmodel.TopicRecommendationRequestStatusFailed {
			t.Fatalf("expected request status %q, got %q", interactionmodel.TopicRecommendationRequestStatusFailed, got)
		}
	})

	t.Run("returns party not found", func(t *testing.T) {
		t.Parallel()

		useCase := mustRequestTopicRecommendationUseCase(
			t,
			stubRequestTopicRecommendationPartyRepository{},
			&stubRequestTopicRecommendationRepository{},
			stubTopicRecommendationIDGenerator{
				id: interactionmodel.NewTopicRecommendationRequestID("request-1"),
			},
			&stubTopicGenerator{},
			&stubTopicRecommendationNotifier{},
		)

		err := useCase.Execute(
			context.Background(),
			RequestTopicRecommendationInput{
				PartyID:     interactionmodel.NewPartyID("party-1"),
				RequesterID: interactionmodel.NewUserID("user-1"),
			},
			func(status RequestTopicRecommendationStatus) error {
				return nil
			},
		)
		if !errors.Is(err, ErrRequestTopicRecommendationPartyNotFound) {
			t.Fatalf("expected error %v, got %v", ErrRequestTopicRecommendationPartyNotFound, err)
		}
	})
}

func mustRequestTopicRecommendationUseCase(
	t *testing.T,
	partyRepository stubRequestTopicRecommendationPartyRepository,
	repository *stubRequestTopicRecommendationRepository,
	idGenerator stubTopicRecommendationIDGenerator,
	generator *stubTopicGenerator,
	notifier *stubTopicRecommendationNotifier,
) RequestTopicRecommendationUseCase {
	t.Helper()

	useCase, err := NewRequestTopicRecommendationUseCase(
		partyRepository,
		interactionmodel.NewRecommendationRateLimitPolicy(60_000),
		repository,
		idGenerator,
		generator,
		notifier,
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return useCase
}

type stubRequestTopicRecommendationPartyRepository struct {
	party *interactionmodel.Party
	err   error
}

func (r stubRequestTopicRecommendationPartyRepository) FindByID(ctx context.Context, id interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return r.party, r.err
}

func (r stubRequestTopicRecommendationPartyRepository) FindActiveByUserID(ctx context.Context, userID interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (r stubRequestTopicRecommendationPartyRepository) Create(ctx context.Context, party *interactionmodel.Party) error {
	return nil
}

func (r stubRequestTopicRecommendationPartyRepository) Update(ctx context.Context, party *interactionmodel.Party) error {
	return nil
}

type stubRequestTopicRecommendationRepository struct {
	recommendation *interactionmodel.PartyTopicRecommendation
	findErr        error
	saveErr        error
	saved          []*interactionmodel.PartyTopicRecommendation
}

func (r *stubRequestTopicRecommendationRepository) FindByPartyID(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) (*interactionmodel.PartyTopicRecommendation, error) {
	return r.recommendation, r.findErr
}

func (r *stubRequestTopicRecommendationRepository) Save(
	ctx context.Context,
	recommendation *interactionmodel.PartyTopicRecommendation,
) error {
	if r.saveErr != nil {
		return r.saveErr
	}

	snapshot, err := interactionmodel.NewPartyTopicRecommendation(
		recommendation.PartyID(),
		recommendation.Requests(),
	)
	if err != nil {
		return err
	}
	r.saved = append(r.saved, &snapshot)
	r.recommendation = recommendation
	return nil
}

type stubTopicRecommendationIDGenerator struct {
	id  interactionmodel.TopicRecommendationRequestID
	err error
}

func (g stubTopicRecommendationIDGenerator) NewTopicRecommendationRequestID() (interactionmodel.TopicRecommendationRequestID, error) {
	return g.id, g.err
}

type stubTopicGenerator struct {
	topics []interactionmodel.GeneratedTopic
	err    error
	called bool
	input  TopicGenerationInput
}

func (g *stubTopicGenerator) Generate(
	ctx context.Context,
	input TopicGenerationInput,
) ([]interactionmodel.GeneratedTopic, error) {
	g.called = true
	g.input = input
	if g.err != nil {
		return nil, g.err
	}
	return append([]interactionmodel.GeneratedTopic(nil), g.topics...), nil
}

type stubTopicRecommendationNotifier struct {
	notifications []TopicRecommendationNotificationInput
	err           error
}

func (n *stubTopicRecommendationNotifier) Execute(
	ctx context.Context,
	input TopicRecommendationNotificationInput,
) error {
	if n.err != nil {
		return n.err
	}
	n.notifications = append(n.notifications, input)
	return nil
}

func assertTopicRecommendationStatuses(
	t *testing.T,
	got []RequestTopicRecommendationStatus,
	want ...RequestTopicRecommendationStatus,
) {
	t.Helper()

	if len(got) != len(want) {
		t.Fatalf("expected statuses %v, got %v", want, got)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Fatalf("expected statuses %v, got %v", want, got)
		}
	}
}

func assertTopicRecommendationNotificationStatuses(
	t *testing.T,
	got []TopicRecommendationNotificationInput,
	want ...RequestTopicRecommendationStatus,
) {
	t.Helper()

	if len(got) != len(want) {
		t.Fatalf("expected notification statuses %v, got %v", want, topicRecommendationNotificationStatuses(got))
	}
	for i := range want {
		if got[i].Status != want[i] {
			t.Fatalf("expected notification statuses %v, got %v", want, topicRecommendationNotificationStatuses(got))
		}
	}
}

func topicRecommendationNotificationStatuses(
	notifications []TopicRecommendationNotificationInput,
) []RequestTopicRecommendationStatus {
	statuses := make([]RequestTopicRecommendationStatus, 0, len(notifications))
	for _, notification := range notifications {
		statuses = append(statuses, notification.Status)
	}
	return statuses
}

func mustUsecaseGeneratedTopic(t *testing.T, rank int32, name string) interactionmodel.GeneratedTopic {
	t.Helper()

	topic, err := interactionmodel.NewGeneratedTopic(rank, name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return topic
}

func mustUsecasePartyTopicRecommendationRequest(
	t *testing.T,
	id string,
	requesterID string,
	requestedAtUnixMs int64,
	statusValue string,
	proposedTopicCount int,
) interactionmodel.PartyTopicRecommendationRequest {
	t.Helper()

	status, err := interactionmodel.NewTopicRecommendationRequestStatus(statusValue)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	request, err := interactionmodel.NewPartyTopicRecommendationRequest(
		interactionmodel.NewTopicRecommendationRequestID(id),
		interactionmodel.NewUserID(requesterID),
		requestedAtUnixMs,
		status,
		proposedTopicCount,
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return request
}

func mustUsecasePartyTopicRecommendation(
	t *testing.T,
	requests []interactionmodel.PartyTopicRecommendationRequest,
) interactionmodel.PartyTopicRecommendation {
	t.Helper()

	recommendation, err := interactionmodel.NewPartyTopicRecommendation(
		interactionmodel.NewPartyID("party-1"),
		requests,
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return recommendation
}
