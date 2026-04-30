package service

import (
	"context"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type stubListPartyMessagesPartyRepository struct {
	party *interactionmodel.Party
	err   error
}

func (s stubListPartyMessagesPartyRepository) FindByID(context.Context, interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return s.party, s.err
}

func (s stubListPartyMessagesPartyRepository) FindActiveByUserID(context.Context, interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (s stubListPartyMessagesPartyRepository) Create(context.Context, *interactionmodel.Party) error {
	return nil
}

func (s stubListPartyMessagesPartyRepository) Update(context.Context, *interactionmodel.Party) error {
	return nil
}

type stubListPartyMessagesQueryRepository struct {
	listLatestPartyMessages func(
		ctx context.Context,
		partyID interactionmodel.PartyID,
		limit int32,
	) ([]*interactionmodel.Message, error)
	listPartyMessagesBefore func(
		ctx context.Context,
		partyID interactionmodel.PartyID,
		beforeMessageID interactionmodel.MessageID,
		limit int32,
	) ([]*interactionmodel.Message, error)
}

func (s stubListPartyMessagesQueryRepository) ListLatestPartyMessages(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	limit int32,
) ([]*interactionmodel.Message, error) {
	if s.listLatestPartyMessages == nil {
		return nil, nil
	}
	return s.listLatestPartyMessages(ctx, partyID, limit)
}

func (s stubListPartyMessagesQueryRepository) ListPartyMessagesBefore(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	beforeMessageID interactionmodel.MessageID,
	limit int32,
) ([]*interactionmodel.Message, error) {
	if s.listPartyMessagesBefore == nil {
		return nil, nil
	}
	return s.listPartyMessagesBefore(ctx, partyID, beforeMessageID, limit)
}

func mustServiceMessageContentPtr(t *testing.T, value string) *interactionmodel.MessageContent {
	t.Helper()

	content, err := interactionmodel.NewMessageContent(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return &content
}

func mustServicePartyWithUsers(t *testing.T, partyID string, userIDs ...string) *interactionmodel.Party {
	t.Helper()

	status, err := interactionmodel.NewPartyStatus(interactionmodel.PartyStatusActive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	users := make([]interactionmodel.User, 0, len(userIDs))
	for _, userID := range userIDs {
		name, err := interactionmodel.NewUserName("User " + userID)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		users = append(users, interactionmodel.NewUser(
			interactionmodel.NewUserID(userID),
			name,
			nil,
		))
	}

	party, err := interactionmodel.NewParty(
		interactionmodel.NewPartyID(partyID),
		status,
		1700000000000,
		1700000000000,
		users,
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return party
}
