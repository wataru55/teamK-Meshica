package model

import "unicode/utf8"

const (
	generatedTopicNameMinLength = 1
)

type GeneratedTopic struct {
	rank int32
	name string
}

type GeneratedTopics struct {
	topics []GeneratedTopic
}

func NewGeneratedTopic(rank int32, name string) (GeneratedTopic, error) {
	if rank <= 0 {
		return GeneratedTopic{}, ErrInvalidGeneratedTopic
	}
	if utf8.RuneCountInString(name) < generatedTopicNameMinLength {
		return GeneratedTopic{}, ErrInvalidGeneratedTopic
	}

	return GeneratedTopic{
		rank: rank,
		name: name,
	}, nil
}

func (t GeneratedTopic) Rank() int32 {
	return t.rank
}

func (t GeneratedTopic) Name() string {
	return t.name
}

func NewGeneratedTopics(topics []GeneratedTopic) (GeneratedTopics, error) {
	if len(topics) != PartyTopicRecommendationTopicCount {
		return GeneratedTopics{}, ErrInvalidTopicRecommendationTopicCount
	}

	topicByRank := make(map[int32]GeneratedTopic, len(topics))
	for _, topic := range topics {
		rank := topic.Rank()
		if rank < 1 || rank > int32(PartyTopicRecommendationTopicCount) {
			return GeneratedTopics{}, ErrInvalidGeneratedTopic
		}
		if _, exists := topicByRank[rank]; exists {
			return GeneratedTopics{}, ErrInvalidGeneratedTopic
		}
		topicByRank[rank] = topic
	}

	orderedTopics := make([]GeneratedTopic, 0, len(topics))
	for rank := int32(1); rank <= int32(PartyTopicRecommendationTopicCount); rank++ {
		topic, exists := topicByRank[rank]
		if !exists {
			return GeneratedTopics{}, ErrInvalidGeneratedTopic
		}
		orderedTopics = append(orderedTopics, topic)
	}

	return GeneratedTopics{topics: orderedTopics}, nil
}

func (t GeneratedTopics) Topics() []GeneratedTopic {
	topics := make([]GeneratedTopic, len(t.topics))
	copy(topics, t.topics)
	return topics
}

func (t GeneratedTopics) Count() int {
	return len(t.topics)
}
