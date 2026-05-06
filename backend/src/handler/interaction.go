package handler

import (
	"context"
	"errors"
	"net/http"
	"strings"

	"connectrpc.com/connect"
	interactionv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/interaction/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/interaction/v1/interactionv1connect"
	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var interactionHandlerTracer = otel.Tracer("backend/src/handler/interaction")

type InteractionHandler struct {
	interactionv1connect.UnimplementedInteractionServiceHandler
	listPartiesUseCase              usecase.ListPartiesUseCase
	listPartyMessagesUseCase        usecase.ListPartyMessagesUseCase
	listPartyParticipantsUseCase    usecase.ListPartyParticipantsUseCase
	sendPartyMessageUseCase         usecase.SendPartyMessageUseCase
	subscribeMyMessageEventsUseCase usecase.SubscribeMyMessageEventsUseCase
	authenticatedUserResolver       authhandler.AuthenticatedUserResolver
	avatarURLBuilder                AvatarURLBuilder
	botUserIDSet                    map[string]struct{}
}

func NewInteractionHandler(
	listPartiesUseCase usecase.ListPartiesUseCase,
	listPartyMessagesUseCase usecase.ListPartyMessagesUseCase,
	listPartyParticipantsUseCase usecase.ListPartyParticipantsUseCase,
	sendPartyMessageUseCase usecase.SendPartyMessageUseCase,
	subscribeMyMessageEventsUseCase usecase.SubscribeMyMessageEventsUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
	avatarURLBuilder AvatarURLBuilder,
	botUserIDs ...interactionmodel.BotID,
) *InteractionHandler {
	if avatarURLBuilder == nil {
		avatarURLBuilder = NewAvatarURLBuilder("")
	}

	botUserIDSet := make(map[string]struct{}, len(botUserIDs))
	for _, botUserID := range botUserIDs {
		botUserIDSet[botUserID.Value()] = struct{}{}
	}

	return &InteractionHandler{
		listPartiesUseCase:              listPartiesUseCase,
		listPartyMessagesUseCase:        listPartyMessagesUseCase,
		listPartyParticipantsUseCase:    listPartyParticipantsUseCase,
		sendPartyMessageUseCase:         sendPartyMessageUseCase,
		subscribeMyMessageEventsUseCase: subscribeMyMessageEventsUseCase,
		authenticatedUserResolver:       authenticatedUserResolver,
		avatarURLBuilder:                avatarURLBuilder,
		botUserIDSet:                    botUserIDSet,
	}
}

func (h *InteractionHandler) ListParties(
	ctx context.Context,
	req *connect.Request[interactionv1.ListPartiesRequest],
) (*connect.Response[interactionv1.ListPartiesResponse], error) {
	ctx, span := interactionHandlerTracer.Start(ctx, "InteractionHandler.ListParties")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.interaction.v1.InteractionService"),
		attribute.String("rpc.method", "ListParties"),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordInteractionError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	summaries, err := h.listPartiesUseCase.Execute(ctx, usecase.ListPartiesInput{
		UserID: userID,
	})
	if err != nil {
		return nil, recordConnectError(span, connect.CodeInternal, err)
	}
	span.SetAttributes(attribute.Int("meshica.party_count", len(summaries)))

	return connect.NewResponse(&interactionv1.ListPartiesResponse{
		Parties: h.newPartySummaryResponses(summaries),
	}), nil
}

func (h *InteractionHandler) ListPartyMessages(
	ctx context.Context,
	req *connect.Request[interactionv1.ListPartyMessagesRequest],
) (*connect.Response[interactionv1.ListPartyMessagesResponse], error) {
	ctx, span := interactionHandlerTracer.Start(ctx, "InteractionHandler.ListPartyMessages")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.interaction.v1.InteractionService"),
		attribute.String("rpc.method", "ListPartyMessages"),
		attribute.String("meshica.party_id", req.Msg.GetPartyId()),
		attribute.Int64("meshica.limit", int64(req.Msg.GetLimit())),
		attribute.Bool("meshica.has_before_message_id", req.Msg.BeforeMessageId != nil),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordInteractionError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	var beforeMessageID *interactionmodel.MessageID
	if req.Msg.BeforeMessageId != nil {
		value := interactionmodel.NewMessageID(req.Msg.GetBeforeMessageId())
		beforeMessageID = &value
	}

	messages, err := h.listPartyMessagesUseCase.Execute(ctx, usecase.ListPartyMessagesInput{
		UserID:          userID,
		PartyID:         interactionmodel.NewPartyID(req.Msg.GetPartyId()),
		Limit:           req.Msg.GetLimit(),
		BeforeMessageID: beforeMessageID,
	})
	if err != nil {
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return nil, recordConnectError(span, connect.CodePermissionDenied, err)
		}
		return nil, recordConnectError(span, connect.CodeInternal, err)
	}
	span.SetAttributes(attribute.Int("meshica.message_count", len(messages)))

	return connect.NewResponse(&interactionv1.ListPartyMessagesResponse{
		Messages: h.newMessageResponses(messages),
	}), nil
}

func (h *InteractionHandler) ListPartyParticipants(
	ctx context.Context,
	req *connect.Request[interactionv1.ListPartyParticipantsRequest],
) (*connect.Response[interactionv1.ListPartyParticipantsResponse], error) {
	ctx, span := interactionHandlerTracer.Start(ctx, "InteractionHandler.ListPartyParticipants")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.interaction.v1.InteractionService"),
		attribute.String("rpc.method", "ListPartyParticipants"),
		attribute.String("meshica.party_id", req.Msg.GetPartyId()),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordInteractionError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	users, err := h.listPartyParticipantsUseCase.Execute(ctx, usecase.ListPartyParticipantsInput{
		UserID:  userID,
		PartyID: interactionmodel.NewPartyID(req.Msg.GetPartyId()),
	})
	if err != nil {
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return nil, recordConnectError(span, connect.CodePermissionDenied, err)
		}
		return nil, recordConnectError(span, connect.CodeInternal, err)
	}
	span.SetAttributes(attribute.Int("meshica.participant_count", len(users)))

	return connect.NewResponse(&interactionv1.ListPartyParticipantsResponse{
		Users: h.newUserResponses(users),
	}), nil
}

func (h *InteractionHandler) SendPartyMessage(
	ctx context.Context,
	req *connect.Request[interactionv1.SendPartyMessageRequest],
) (*connect.Response[interactionv1.SendPartyMessageResponse], error) {
	ctx, span := interactionHandlerTracer.Start(ctx, "InteractionHandler.SendPartyMessage")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.interaction.v1.InteractionService"),
		attribute.String("rpc.method", "SendPartyMessage"),
		attribute.String("meshica.party_id", req.Msg.GetPartyId()),
		attribute.Bool("meshica.has_content", strings.TrimSpace(req.Msg.GetContent()) != ""),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordInteractionError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	contentValue := strings.TrimSpace(req.Msg.GetContent())
	if contentValue == "" {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, errors.New("content is required"))
	}

	content, err := interactionmodel.NewMessageContent(contentValue)
	if err != nil {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, err)
	}

	message, err := h.sendPartyMessageUseCase.Execute(ctx, usecase.SendPartyMessageInput{
		PartyID:  interactionmodel.NewPartyID(req.Msg.GetPartyId()),
		SenderID: userID,
		Content:  &content,
	})
	if err != nil {
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return nil, recordConnectError(span, connect.CodePermissionDenied, err)
		}
		return nil, recordConnectError(span, connect.CodeInternal, err)
	}
	span.SetAttributes(attribute.String("meshica.message_id", message.ID().Value()))

	return connect.NewResponse(&interactionv1.SendPartyMessageResponse{
		Message: h.newMessageResponse(message),
	}), nil
}

func (h *InteractionHandler) SubscribeMyMessageEvents(
	ctx context.Context,
	req *connect.Request[interactionv1.SubscribeMyMessageEventsRequest],
	stream *connect.ServerStream[interactionv1.PartyMessageEvent],
) error {
	ctx, span := interactionHandlerTracer.Start(ctx, "InteractionHandler.SubscribeMyMessageEvents")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.interaction.v1.InteractionService"),
		attribute.String("rpc.method", "SubscribeMyMessageEvents"),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return recordInteractionError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	eventCount := 0
	err = h.subscribeMyMessageEventsUseCase.Execute(ctx, userID, func(message *interactionmodel.Message) error {
		if err := stream.Send(&interactionv1.PartyMessageEvent{
			Message: h.newMessageResponse(message),
		}); err != nil {
			span.SetAttributes(attribute.String("meshica.stream_outcome", "send_error"))
			span.RecordError(err)
			return err
		}
		eventCount++
		span.AddEvent(
			"interaction.message_event_sent",
			trace.WithAttributes(
				attribute.String("meshica.party_id", message.PartyID().Value()),
				attribute.String("meshica.message_id", message.ID().Value()),
			),
		)
		return nil
	})
	span.SetAttributes(attribute.Int("meshica.message_event_count", eventCount))
	if err != nil {
		return recordConnectError(span, connect.CodeInternal, err)
	}
	if ctx.Err() != nil {
		span.SetAttributes(attribute.String("meshica.stream_outcome", "client_closed"))
	} else {
		span.SetAttributes(attribute.String("meshica.stream_outcome", "completed"))
	}
	return nil
}

func (h *InteractionHandler) resolveLoginUserID(ctx context.Context, header http.Header) (interactionmodel.UserID, error) {
	loginUserID, err := h.authenticatedUserResolver.Resolve(ctx, header)
	if err != nil {
		return interactionmodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, err)
	}
	return interactionmodel.NewUserID(loginUserID.Value()), nil
}

func recordInteractionError(span trace.Span, err error) error {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
	return err
}

func (h *InteractionHandler) newPartySummaryResponses(summaries []interactionrepository.ListPartiesSummary) []*interactionv1.PartySummary {
	responses := make([]*interactionv1.PartySummary, 0, len(summaries))
	for _, summary := range summaries {
		responses = append(responses, &interactionv1.PartySummary{
			Party:       newPartyResponse(summary.Party),
			LastMessage: h.newMessageResponse(summary.LastMessage),
		})
	}
	return responses
}

func newPartyResponse(party *interactionmodel.Party) *interactionv1.Party {
	if party == nil {
		return nil
	}
	return &interactionv1.Party{
		Id:              party.ID().Value(),
		CreatedAtUnixMs: party.CreatedAtUnixMs(),
		UpdatedAtUnixMs: party.UpdatedAtUnixMs(),
	}
}

func (h *InteractionHandler) newMessageResponse(message *interactionmodel.Message) *interactionv1.Message {
	if message == nil {
		return nil
	}

	response := &interactionv1.Message{
		Id:              message.ID().Value(),
		PartyId:         message.PartyID().Value(),
		SenderId:        message.SenderID().Value(),
		IsBot:           h.isBotUserID(message.SenderID()),
		CreatedAtUnixMs: message.CreatedAtUnixMs(),
		UpdatedAtUnixMs: message.UpdatedAtUnixMs(),
	}
	if message.Content() != nil {
		response.Content = message.Content().Value()
	}
	if previewImageURL := message.PreviewImageURL(); previewImageURL != nil {
		response.OgpImageUrl = previewImageURL
	}
	if previewImageDescription := message.PreviewImageDescription(); previewImageDescription != nil {
		response.OgpImageDescription = previewImageDescription
	}
	return response
}

func (h *InteractionHandler) newMessageResponses(messages []*interactionmodel.Message) []*interactionv1.Message {
	responses := make([]*interactionv1.Message, 0, len(messages))
	for _, message := range messages {
		responses = append(responses, h.newMessageResponse(message))
	}
	return responses
}

func (h *InteractionHandler) isBotUserID(userID interactionmodel.UserID) bool {
	_, exists := h.botUserIDSet[userID.Value()]
	return exists
}

func (h *InteractionHandler) newUserResponses(users []interactionmodel.User) []*interactionv1.User {
	responses := make([]*interactionv1.User, 0, len(users))
	for _, user := range users {
		response := &interactionv1.User{
			Id:   user.ID().Value(),
			Name: user.Name().Value(),
		}
		if user.AvatarPath() != nil {
			response.AvatarUrl = h.avatarURLBuilder.Build(user.AvatarPath().Value())
		}
		responses = append(responses, response)
	}
	return responses
}
