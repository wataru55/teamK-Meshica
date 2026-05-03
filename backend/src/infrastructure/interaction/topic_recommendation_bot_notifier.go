package interaction

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

var (
	ErrTopicRecommendationMessageRepositoryNotConfigured  = errors.New("topic recommendation message repository is not configured")
	ErrTopicRecommendationMessageIDGeneratorNotConfigured = errors.New("topic recommendation message id generator is not configured")
	ErrTopicRecommendationBotNotConfigured                = errors.New("topic recommendation bot is not configured")
)

type TopicRecommendationBotNotifier struct {
	messageRepository  *PostgresMessageRepository
	messageIDGenerator *MessageIDGenerator
	bot                interactionmodel.Bot
}

var _ usecase.TopicRecommendationNotifier = (*TopicRecommendationBotNotifier)(nil)

func NewTopicRecommendationBotNotifier(
	messageRepository *PostgresMessageRepository,
	messageIDGenerator *MessageIDGenerator,
	bot interactionmodel.Bot,
) (*TopicRecommendationBotNotifier, error) {
	if messageRepository == nil {
		return nil, ErrTopicRecommendationMessageRepositoryNotConfigured
	}
	if messageIDGenerator == nil {
		return nil, ErrTopicRecommendationMessageIDGeneratorNotConfigured
	}
	if bot.ID().Value() == "" {
		return nil, ErrTopicRecommendationBotNotConfigured
	}

	return &TopicRecommendationBotNotifier{
		messageRepository:  messageRepository,
		messageIDGenerator: messageIDGenerator,
		bot:                bot,
	}, nil
}

func (n *TopicRecommendationBotNotifier) Execute(
	ctx context.Context,
	input usecase.TopicRecommendationNotificationInput,
) error {
	content, ok := topicRecommendationMessageContent(input)
	if !ok {
		return nil
	}

	messageID, err := n.messageIDGenerator.NewMessageID()
	if err != nil {
		return err
	}
	messageContent, err := interactionmodel.NewMessageContent(content)
	if err != nil {
		return err
	}

	nowUnixMilli := time.Now().UnixMilli()
	message := interactionmodel.NewMessage(
		messageID,
		input.PartyID,
		interactionmodel.NewUserID(n.bot.ID().Value()),
		&messageContent,
		nowUnixMilli,
		nowUnixMilli,
	)
	return n.messageRepository.Create(ctx, message)
}

func topicRecommendationMessageContent(
	input usecase.TopicRecommendationNotificationInput,
) (string, bool) {
	switch input.Status {
	case usecase.RequestTopicRecommendationStatusInProgress:
		return "トピックレコメンドを受け付けました。トピックを考えています。", true
	case usecase.RequestTopicRecommendationStatusSucceeded:
		return generatedTopicsMessageContent(input.Topics), true
	case usecase.RequestTopicRecommendationStatusRateLimited:
		return "トピックレコメンドは1分に1回までです。少し待ってからもう一度お試しください。", true
	case usecase.RequestTopicRecommendationStatusFailed:
		return "トピックの取得に失敗しました。時間を置いてお試しください。", true
	default:
		return "", false
	}
}

func generatedTopicsMessageContent(topics interactionmodel.GeneratedTopics) string {
	var builder strings.Builder
	builder.WriteString("こんな話題はどうですか？\n\n")
	for _, topic := range topics.Topics() {
		builder.WriteString(fmt.Sprintf("%d. %s\n", topic.Rank(), topic.Name()))
	}
	return strings.TrimRight(builder.String(), "\n")
}
