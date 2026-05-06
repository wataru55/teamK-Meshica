package interaction

import (
	"context"
	"fmt"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type DestinationRecommendationBotMessageSender struct {
	messageRepository  *PostgresMessageRepository
	messageIDGenerator *MessageIDGenerator
}

func NewDestinationRecommendationBotMessageSender(
	messageRepository *PostgresMessageRepository,
	messageIDGenerator *MessageIDGenerator,
) *DestinationRecommendationBotMessageSender {
	return &DestinationRecommendationBotMessageSender{
		messageRepository:  messageRepository,
		messageIDGenerator: messageIDGenerator,
	}
}

func (s *DestinationRecommendationBotMessageSender) Send(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	botID interactionmodel.BotID,
	plan interactionmodel.BotMessagePlan,
) error {
	messageID, err := s.messageIDGenerator.NewMessageID()
	if err != nil {
		return err
	}

	content, err := interactionmodel.NewMessageContent(botMessageContent(plan))
	if err != nil {
		return err
	}

	nowUnixMilli := time.Now().UnixMilli()
	message := interactionmodel.NewMessageWithPreviewImage(
		messageID,
		partyID,
		interactionmodel.NewUserID(botID.Value()),
		&content,
		botMessagePreviewImageURL(plan),
		botMessagePreviewImageDescription(plan),
		nowUnixMilli,
		nowUnixMilli,
	)

	return s.messageRepository.Create(ctx, message)
}

func botMessageContent(plan interactionmodel.BotMessagePlan) string {
	switch plan.Kind().Value() {
	case interactionmodel.BotMessageKindAccepted:
		return "リクエストを受け付けました。おすすめのランチ先を探しています。"
	case interactionmodel.BotMessageKindSucceededSummary:
		return fmt.Sprintf("%d件の飲食店が見つかりました。", len(plan.Destinations()))
	case interactionmodel.BotMessageKindDestinationURL:
		destinations := plan.Destinations()
		if len(destinations) == 0 {
			return "おすすめ候補を見つけました。"
		}
		return destinations[0].URL()
	case interactionmodel.BotMessageKindNoDestinationFound:
		return "新しいおすすめの目的地は取得できませんでした。"
	case interactionmodel.BotMessageKindRateLimited:
		return "目的地レコメンドは1分に1回までです。少し待ってからもう一度お試しください。"
	case interactionmodel.BotMessageKindFailed:
		return "おすすめのランチ先を探しましたが、処理に失敗しました。少し時間をおいてもう一度お試しください。"
	default:
		return "目的地レコメンド結果を送信します。"
	}
}

func botMessagePreviewImageURL(plan interactionmodel.BotMessagePlan) *string {
	if plan.Kind().Value() != interactionmodel.BotMessageKindDestinationURL {
		return nil
	}
	destinations := plan.Destinations()
	if len(destinations) == 0 {
		return nil
	}
	return destinations[0].ImageURL()
}

func botMessagePreviewImageDescription(plan interactionmodel.BotMessagePlan) *string {
	if plan.Kind().Value() != interactionmodel.BotMessageKindDestinationURL {
		return nil
	}
	destinations := plan.Destinations()
	if len(destinations) == 0 {
		return nil
	}
	name := destinations[0].Name()
	return &name
}
