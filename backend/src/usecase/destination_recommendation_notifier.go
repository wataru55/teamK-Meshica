package usecase

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

var (
	ErrDestinationRecommendationBotSenderNotConfigured = errors.New("destination recommendation bot sender is not configured")
	ErrDestinationRecommendationBotNotConfigured       = errors.New("destination recommendation bot is not configured")
)

type DestinationRecommendationBotMessageSender interface {
	Send(
		ctx context.Context,
		partyID interactionmodel.PartyID,
		botID interactionmodel.BotID,
		plan interactionmodel.BotMessagePlan,
	) error
}

type destinationRecommendationBotNotifier struct {
	botSender DestinationRecommendationBotMessageSender
	bot       interactionmodel.Bot
}

func NewDestinationRecommendationBotNotifier(
	botSender DestinationRecommendationBotMessageSender,
	bot interactionmodel.Bot,
) (DestinationRecommendationNotifier, error) {
	if botSender == nil {
		return nil, ErrDestinationRecommendationBotSenderNotConfigured
	}
	if bot.ID().Value() == "" {
		return nil, ErrDestinationRecommendationBotNotConfigured
	}

	return &destinationRecommendationBotNotifier{
		botSender: botSender,
		bot:       bot,
	}, nil
}

func (n *destinationRecommendationBotNotifier) Execute(
	ctx context.Context,
	input DestinationRecommendationNotificationInput,
) error {
	switch input.Status {
	case RequestDestinationRecommendationStatusInProgress:
		return n.send(ctx, input.PartyID, interactionmodel.BotMessageKindAccepted, nil)
	case RequestDestinationRecommendationStatusSucceeded:
		if err := n.send(ctx, input.PartyID, interactionmodel.BotMessageKindSucceededSummary, input.Destinations); err != nil {
			return err
		}
		for _, destination := range input.Destinations {
			if err := n.send(ctx, input.PartyID, interactionmodel.BotMessageKindDestinationURL, []interactionmodel.Destination{destination}); err != nil {
				return err
			}
		}
		return nil
	case RequestDestinationRecommendationStatusNoDestinationFound:
		return n.send(ctx, input.PartyID, interactionmodel.BotMessageKindNoDestinationFound, nil)
	case RequestDestinationRecommendationStatusRateLimited:
		return n.send(ctx, input.PartyID, interactionmodel.BotMessageKindRateLimited, nil)
	case RequestDestinationRecommendationStatusFailed:
		return n.send(ctx, input.PartyID, interactionmodel.BotMessageKindFailed, nil)
	default:
		return nil
	}
}

func (n *destinationRecommendationBotNotifier) send(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	kindValue string,
	destinations []interactionmodel.Destination,
) error {
	kind, err := interactionmodel.NewBotMessageKind(kindValue)
	if err != nil {
		return err
	}
	return n.botSender.Send(ctx, partyID, n.bot.ID(), interactionmodel.NewBotMessagePlan(kind, destinations))
}
