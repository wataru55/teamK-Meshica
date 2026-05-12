package model

type Message struct {
	id                      MessageID
	partyID                 PartyID
	senderID                UserID
	content                 *MessageContent
	previewImageURL         *string
	previewImageDescription *string
	createdAtUnixMs         int64
	updatedAtUnixMs         int64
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

func NewMessageWithPreviewImage(
	id MessageID,
	partyID PartyID,
	senderID UserID,
	content *MessageContent,
	previewImageURL *string,
	previewImageDescription *string,
	createdAtUnixMs int64,
	updatedAtUnixMs int64,
) *Message {
	message := NewMessage(id, partyID, senderID, content, createdAtUnixMs, updatedAtUnixMs)
	message.previewImageURL = cloneMessageStringPtr(previewImageURL)
	message.previewImageDescription = cloneMessageStringPtr(previewImageDescription)
	return message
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

func (m *Message) PreviewImageURL() *string {
	return cloneMessageStringPtr(m.previewImageURL)
}

func (m *Message) PreviewImageDescription() *string {
	return cloneMessageStringPtr(m.previewImageDescription)
}

func (m *Message) CreatedAtUnixMs() int64 {
	return m.createdAtUnixMs
}

func (m *Message) UpdatedAtUnixMs() int64 {
	return m.updatedAtUnixMs
}

func cloneMessageStringPtr(value *string) *string {
	if value == nil {
		return nil
	}
	cloned := *value
	return &cloned
}
