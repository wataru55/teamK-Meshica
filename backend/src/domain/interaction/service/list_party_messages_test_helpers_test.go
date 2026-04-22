package service

import (
	"context"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type stubListPartyMessagesPartyRepository struct {
	hasUser bool
	err     error
}

func (s stubListPartyMessagesPartyRepository) FindByID(context.Context, interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (s stubListPartyMessagesPartyRepository) FindActiveByUserID(context.Context, interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (s stubListPartyMessagesPartyRepository) HasUser(
	context.Context,
	interactionmodel.PartyID,
	interactionmodel.UserID,
) (bool, error) {
	return s.hasUser, s.err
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
