package handler

import (
	"context"
	"errors"
	"net/http"
	"testing"

	"connectrpc.com/connect"
	buddyv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/buddy/v1"
	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

func TestBuddyHandlerCreateBuddy(t *testing.T) {
	t.Parallel()

	t.Run("creates buddy", func(t *testing.T) {
		t.Parallel()

		handler := NewBuddyHandler(
			stubCreateBuddyUseCase{
				execute: func(_ context.Context, input usecase.CreateBuddyInput) (*buddymodel.Buddy, error) {
					if input.MyUserID.Value() != "user-1" {
						t.Fatalf("expected login user id %q, got %q", "user-1", input.MyUserID.Value())
					}
					if input.BuddyUserID.Value() != "user-2" {
						t.Fatalf("expected buddy user id %q, got %q", "user-2", input.BuddyUserID.Value())
					}
					return mustNewHandlerBuddy(t, "buddy-1", "user-1", "user-2"), nil
				},
			},
			stubDeleteMyBuddyUseCase{},
			stubGetMyBuddyUseCase{},
			stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "user-1", nil }},
		)

		res, err := handler.CreateBuddy(context.Background(), connect.NewRequest(&buddyv1.CreateBuddyRequest{
			BuddyUserId: "user-2",
		}))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := res.Msg.GetBuddy().GetBuddyId(); got != "buddy-1" {
			t.Fatalf("expected buddy id %q, got %q", "buddy-1", got)
		}
		if got := res.Msg.GetBuddy().GetBuddyUserId(); got != "user-2" {
			t.Fatalf("expected buddy user id %q, got %q", "user-2", got)
		}
	})

	t.Run("returns invalid argument when buddy user id is empty", func(t *testing.T) {
		t.Parallel()

		handler := NewBuddyHandler(
			stubCreateBuddyUseCase{},
			stubDeleteMyBuddyUseCase{},
			stubGetMyBuddyUseCase{},
			stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "user-1", nil }},
		)

		_, err := handler.CreateBuddy(context.Background(), connect.NewRequest(&buddyv1.CreateBuddyRequest{}))
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})
}

func TestBuddyHandlerDeleteMyBuddy(t *testing.T) {
	t.Parallel()

	handler := NewBuddyHandler(
		stubCreateBuddyUseCase{},
		stubDeleteMyBuddyUseCase{
			execute: func(_ context.Context, userID buddymodel.UserID) error {
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user id %q, got %q", "user-1", got)
				}
				return nil
			},
		},
		stubGetMyBuddyUseCase{},
		stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "user-1", nil }},
	)

	_, err := handler.DeleteMyBuddy(context.Background(), connect.NewRequest(&buddyv1.DeleteMyBuddyRequest{}))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
}

func TestBuddyHandlerGetMyBuddy(t *testing.T) {
	t.Parallel()

	t.Run("returns buddy when present", func(t *testing.T) {
		t.Parallel()

		handler := NewBuddyHandler(
			stubCreateBuddyUseCase{},
			stubDeleteMyBuddyUseCase{},
			stubGetMyBuddyUseCase{
				execute: func(_ context.Context, userID buddymodel.UserID) (*usecase.GetMyBuddyOutput, error) {
					if got := userID.Value(); got != "user-1" {
						t.Fatalf("expected user id %q, got %q", "user-1", got)
					}
					buddy := mustNewHandlerBuddy(t, "buddy-1", "user-1", "user-2")
					buddyUserID := buddymodel.NewUserID("user-2")
					return &usecase.GetMyBuddyOutput{
						HasBuddy:    true,
						Buddy:       buddy,
						BuddyUserID: &buddyUserID,
					}, nil
				},
			},
			stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "user-1", nil }},
		)

		res, err := handler.GetMyBuddy(context.Background(), connect.NewRequest(&buddyv1.GetMyBuddyRequest{}))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !res.Msg.GetHasBuddy() {
			t.Fatal("expected has_buddy to be true")
		}
		if got := res.Msg.GetBuddy().GetBuddyId(); got != "buddy-1" {
			t.Fatalf("expected buddy id %q, got %q", "buddy-1", got)
		}
	})

	t.Run("returns absent buddy when not present", func(t *testing.T) {
		t.Parallel()

		handler := NewBuddyHandler(
			stubCreateBuddyUseCase{},
			stubDeleteMyBuddyUseCase{},
			stubGetMyBuddyUseCase{
				execute: func(context.Context, buddymodel.UserID) (*usecase.GetMyBuddyOutput, error) {
					return &usecase.GetMyBuddyOutput{HasBuddy: false}, nil
				},
			},
			stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "user-1", nil }},
		)

		res, err := handler.GetMyBuddy(context.Background(), connect.NewRequest(&buddyv1.GetMyBuddyRequest{}))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if res.Msg.Buddy != nil {
			t.Fatal("expected buddy to be absent")
		}
		if res.Msg.GetHasBuddy() {
			t.Fatal("expected has_buddy to be false")
		}
	})
}

type stubCreateBuddyUseCase struct {
	execute func(ctx context.Context, input usecase.CreateBuddyInput) (*buddymodel.Buddy, error)
}

func (s stubCreateBuddyUseCase) Execute(ctx context.Context, input usecase.CreateBuddyInput) (*buddymodel.Buddy, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}

type stubDeleteMyBuddyUseCase struct {
	execute func(ctx context.Context, userID buddymodel.UserID) error
}

func (s stubDeleteMyBuddyUseCase) Execute(ctx context.Context, userID buddymodel.UserID) error {
	if s.execute == nil {
		return nil
	}
	return s.execute(ctx, userID)
}

type stubGetMyBuddyUseCase struct {
	execute func(ctx context.Context, userID buddymodel.UserID) (*usecase.GetMyBuddyOutput, error)
}

func (s stubGetMyBuddyUseCase) Execute(ctx context.Context, userID buddymodel.UserID) (*usecase.GetMyBuddyOutput, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, userID)
}

func mustNewHandlerBuddy(t *testing.T, buddyID string, userID1 string, userID2 string) *buddymodel.Buddy {
	t.Helper()
	buddy, err := buddymodel.NewBuddy(
		buddymodel.NewBuddyID(buddyID),
		[]buddymodel.UserID{
			buddymodel.NewUserID(userID1),
			buddymodel.NewUserID(userID2),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return buddy
}

func TestMapBuddyError(t *testing.T) {
	t.Parallel()

	assertConnectErrorCode(t, mapBuddyError(usecase.ErrBuddyAlreadyExists), connect.CodeAlreadyExists)
	assertConnectErrorCode(t, mapBuddyError(usecase.ErrBuddyOperationNotAllowedWhileWaiting), connect.CodeFailedPrecondition)
	assertConnectErrorCode(t, mapBuddyError(buddymodel.ErrDuplicatedBuddyMember), connect.CodeInvalidArgument)
	assertConnectErrorCode(t, mapBuddyError(errors.New("boom")), connect.CodeInternal)
}
