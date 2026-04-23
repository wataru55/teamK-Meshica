//
//  Generated code. Do not modify.
//  source: public/buddy/v1/buddy.proto
//

import "package:connectrpc/connect.dart" as connect;
import "buddy.pb.dart" as publicbuddyv1buddy;
import "buddy.connect.spec.dart" as specs;

extension type BuddyServiceClient (connect.Transport _transport) {
  Future<publicbuddyv1buddy.CreateBuddyResponse> createBuddy(
    publicbuddyv1buddy.CreateBuddyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.BuddyService.createBuddy,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publicbuddyv1buddy.DeleteMyBuddyResponse> deleteMyBuddy(
    publicbuddyv1buddy.DeleteMyBuddyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.BuddyService.deleteMyBuddy,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publicbuddyv1buddy.GetMyBuddyResponse> getMyBuddy(
    publicbuddyv1buddy.GetMyBuddyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.BuddyService.getMyBuddy,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
