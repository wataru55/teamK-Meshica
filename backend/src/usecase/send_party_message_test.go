package usecase

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
)

func TestSendPartyMessageUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("creates and saves message", func(t *testing.T) {
		t.Parallel()

		content := mustUsecaseMessageContent(t, "hello")
		repo := &stubSendPartyMessageRepository{}
		service := &stubUsecaseSendMessageService{}
		useCase, err := NewSendPartyMessageUseCase(
			service,
			repo,
			stubMessageIDGenerator{id: interactionmodel.NewMessageID("message-1")},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		message, err := useCase.Execute(context.Background(), SendPartyMessageInput{
			PartyID:  interactionmodel.NewPartyID("party-1"),
			SenderID: interactionmodel.NewUserID("user-1"),
			Content:  &content,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if message.ID().Value() != "message-1" {
			t.Fatalf("expected message id %q, got %q", "message-1", message.ID().Value())
		}
		if message.CreatedAtUnixMs() <= 0 {
			t.Fatalf("expected created at to be positive, got %d", message.CreatedAtUnixMs())
		}
		if message.UpdatedAtUnixMs() != message.CreatedAtUnixMs() {
			t.Fatalf("expected updated at %d, got %d", message.CreatedAtUnixMs(), message.UpdatedAtUnixMs())
		}
		if repo.created == nil {
			t.Fatal("expected message to be saved")
		}
		if service.sent == nil {
			t.Fatal("expected message to be created by send message service")
		}
	})

	t.Run("returns error when send message service rejects sender", func(t *testing.T) {
		t.Parallel()

		expectedErr := interactionmodel.ErrUserNotInParty
		useCase, err := NewSendPartyMessageUseCase(
			&stubUsecaseSendMessageService{err: expectedErr},
			&stubSendPartyMessageRepository{},
			stubMessageIDGenerator{id: interactionmodel.NewMessageID("message-1")},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = useCase.Execute(context.Background(), SendPartyMessageInput{
			PartyID:  interactionmodel.NewPartyID("party-1"),
			SenderID: interactionmodel.NewUserID("user-1"),
		})
		if !errors.Is(err, expectedErr) {
			t.Fatalf("expected error %v, got %v", expectedErr, err)
		}
	})

	t.Run("returns setup error when send message service is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewSendPartyMessageUseCase(
			nil,
			nil,
			stubMessageIDGenerator{id: interactionmodel.NewMessageID("message-1")},
		)
		if !errors.Is(err, ErrSendPartyMessageServiceNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrSendPartyMessageServiceNotConfigured, err)
		}
	})

	t.Run("returns setup error when message repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewSendPartyMessageUseCase(
			&stubUsecaseSendMessageService{},
			nil,
			stubMessageIDGenerator{id: interactionmodel.NewMessageID("message-1")},
		)
		if !errors.Is(err, ErrSendPartyMessageRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrSendPartyMessageRepositoryNotConfigured, err)
		}
	})
}

type stubUsecaseSendMessageService struct {
	sent *interactionmodel.Message
	err  error
}

func (s *stubUsecaseSendMessageService) CreateMessage(
	ctx context.Context,
	input interactionservice.CreateMessageInput,
) (*interactionmodel.Message, error) {
	if s.err != nil {
		return nil, s.err
	}
	s.sent = interactionmodel.NewMessage(
		input.MessageID,
		input.PartyID,
		input.SenderID,
		input.Content,
		input.CreatedAtUnixMs,
		input.UpdatedAtUnixMs,
	)
	return s.sent, nil
}

type stubSendPartyMessageRepository struct {
	created *interactionmodel.Message
}

func (r *stubSendPartyMessageRepository) FindByID(ctx context.Context, id interactionmodel.MessageID) (*interactionmodel.Message, error) {
	return nil, nil
}

func (r *stubSendPartyMessageRepository) ListByPartyID(ctx context.Context, partyID interactionmodel.PartyID) ([]*interactionmodel.Message, error) {
	return nil, nil
}

func (r *stubSendPartyMessageRepository) Create(ctx context.Context, message *interactionmodel.Message) error {
	r.created = message
	return nil
}

type stubMessageIDGenerator struct {
	id  interactionmodel.MessageID
	err error
}

func (g stubMessageIDGenerator) NewMessageID() (interactionmodel.MessageID, error) {
	return g.id, g.err
}

func mustUsecaseMessageContent(t *testing.T, value string) interactionmodel.MessageContent {
	t.Helper()

	content, err := interactionmodel.NewMessageContent(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return content
}
