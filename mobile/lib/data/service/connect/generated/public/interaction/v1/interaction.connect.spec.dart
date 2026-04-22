//
//  Generated code. Do not modify.
//  source: public/interaction/v1/interaction.proto
//

import "package:connectrpc/connect.dart" as connect;
import "interaction.pb.dart" as publicinteractionv1interaction;

abstract final class InteractionService {
  /// Fully-qualified name of the InteractionService service.
  static const name = 'public.interaction.v1.InteractionService';

  static const listParties = connect.Spec(
    '/$name/ListParties',
    connect.StreamType.unary,
    publicinteractionv1interaction.ListPartiesRequest.new,
    publicinteractionv1interaction.ListPartiesResponse.new,
  );

  static const sendPartyMessage = connect.Spec(
    '/$name/SendPartyMessage',
    connect.StreamType.unary,
    publicinteractionv1interaction.SendPartyMessageRequest.new,
    publicinteractionv1interaction.SendPartyMessageResponse.new,
  );

  static const listPartyMessages = connect.Spec(
    '/$name/ListPartyMessages',
    connect.StreamType.unary,
    publicinteractionv1interaction.ListPartyMessagesRequest.new,
    publicinteractionv1interaction.ListPartyMessagesResponse.new,
  );

  static const listPartyParticipants = connect.Spec(
    '/$name/ListPartyParticipants',
    connect.StreamType.unary,
    publicinteractionv1interaction.ListPartyParticipantsRequest.new,
    publicinteractionv1interaction.ListPartyParticipantsResponse.new,
  );

  static const subscribeMyMessageEvents = connect.Spec(
    '/$name/SubscribeMyMessageEvents',
    connect.StreamType.server,
    publicinteractionv1interaction.SubscribeMyMessageEventsRequest.new,
    publicinteractionv1interaction.PartyMessageEvent.new,
  );
}
