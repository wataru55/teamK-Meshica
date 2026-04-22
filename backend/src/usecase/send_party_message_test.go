package usecase

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

func TestSendPartyMessageUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("creates and saves message", func(t *testing.T) {
		t.Parallel()

		content := mustUsecaseMessageContent(t, "hello")
		repo := &stubSendPartyMessageRepository{}
		useCase, err := NewSendPartyMessageUseCase(
			stubSendPartyMessagePartyRepository{hasUser: true},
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
	})

	t.Run("returns error when membership service rejects sender", func(t *testing.T) {
		t.Parallel()

		expectedErr := interactionmodel.ErrUserNotInParty
		useCase, err := NewSendPartyMessageUseCase(
			stubSendPartyMessagePartyRepository{hasUser: false},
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

	t.Run("returns setup error when repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewSendPartyMessageUseCase(
			nil,
			nil,
			stubMessageIDGenerator{id: interactionmodel.NewMessageID("message-1")},
		)
		if !errors.Is(err, ErrSendPartyMessagePartyRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrSendPartyMessagePartyRepositoryNotConfigured, err)
		}
	})

	t.Run("returns setup error when message repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewSendPartyMessageUseCase(
			stubSendPartyMessagePartyRepository{hasUser: true},
			nil,
			stubMessageIDGenerator{id: interactionmodel.NewMessageID("message-1")},
		)
		if !errors.Is(err, ErrSendPartyMessageRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrSendPartyMessageRepositoryNotConfigured, err)
		}
	})
}

type stubSendPartyMessagePartyRepository struct {
	hasUser bool
	err     error
}

func (r stubSendPartyMessagePartyRepository) FindByID(ctx context.Context, id interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (r stubSendPartyMessagePartyRepository) FindActiveByUserID(ctx context.Context, userID interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (r stubSendPartyMessagePartyRepository) HasUser(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	userID interactionmodel.UserID,
) (bool, error) {
	return r.hasUser, r.err
}

func (r stubSendPartyMessagePartyRepository) Create(ctx context.Context, party *interactionmodel.Party) error {
	return nil
}

func (r stubSendPartyMessagePartyRepository) Update(ctx context.Context, party *interactionmodel.Party) error {
	return nil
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
