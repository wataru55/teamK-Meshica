package model

// REVIEW: partyにmessageを送信する操作はdomainモデルにどうやって記述するんや、、、？
type Message struct {
	id              MessageID
	partyID         PartyID
	senderID        UserID
	content         *MessageContent
	createdAtUnixMs int64
	updatedAtUnixMs int64
}

func NewMessage(
	id MessageID,
	partyID PartyID,
	senderID UserID,
	content *MessageContent,
	createdAtUnixMs int64,
	updatedAtUnixMs int64,
) *Message {
	return &Message{
		id:              id,
		partyID:         partyID,
		senderID:        senderID,
		content:         content,
		createdAtUnixMs: createdAtUnixMs,
		updatedAtUnixMs: updatedAtUnixMs,
	}
}

func (m *Message) ID() MessageID {
	return m.id
}

func (m *Message) PartyID() PartyID {
	return m.partyID
}

func (m *Message) SenderID() UserID {
	return m.senderID
}

func (m *Message) Content() *MessageContent {
	return m.content
}

func (m *Message) CreatedAtUnixMs() int64 {
	return m.createdAtUnixMs
}

func (m *Message) UpdatedAtUnixMs() int64 {
	return m.updatedAtUnixMs
}
