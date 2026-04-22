//
//  Generated code. Do not modify.
//  source: public/interaction/v1/interaction.proto
//

import "package:connectrpc/connect.dart" as connect;
import "interaction.pb.dart" as publicinteractionv1interaction;
import "interaction.connect.spec.dart" as specs;

extension type InteractionServiceClient (connect.Transport _transport) {
  Future<publicinteractionv1interaction.ListPartiesResponse> listParties(
    publicinteractionv1interaction.ListPartiesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.InteractionService.listParties,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publicinteractionv1interaction.SendPartyMessageResponse> sendPartyMessage(
    publicinteractionv1interaction.SendPartyMessageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.InteractionService.sendPartyMessage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publicinteractionv1interaction.ListPartyMessagesResponse> listPartyMessages(
    publicinteractionv1interaction.ListPartyMessagesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.InteractionService.listPartyMessages,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publicinteractionv1interaction.ListPartyParticipantsResponse> listPartyParticipants(
    publicinteractionv1interaction.ListPartyParticipantsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.InteractionService.listPartyParticipants,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Stream<publicinteractionv1interaction.PartyMessageEvent> subscribePartyMessages(
    Stream<publicinteractionv1interaction.SubscribePartyMessagesRequest> input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).bidi(
      specs.InteractionService.subscribePartyMessages,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
