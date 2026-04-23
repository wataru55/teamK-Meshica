//
//  Generated code. Do not modify.
//  source: public/buddy/v1/buddy.proto
//

import "package:connectrpc/connect.dart" as connect;
import "buddy.pb.dart" as publicbuddyv1buddy;

abstract final class BuddyService {
  /// Fully-qualified name of the BuddyService service.
  static const name = 'public.buddy.v1.BuddyService';

  static const createBuddy = connect.Spec(
    '/$name/CreateBuddy',
    connect.StreamType.unary,
    publicbuddyv1buddy.CreateBuddyRequest.new,
    publicbuddyv1buddy.CreateBuddyResponse.new,
  );

  static const deleteMyBuddy = connect.Spec(
    '/$name/DeleteMyBuddy',
    connect.StreamType.unary,
    publicbuddyv1buddy.DeleteMyBuddyRequest.new,
    publicbuddyv1buddy.DeleteMyBuddyResponse.new,
  );

  static const getMyBuddy = connect.Spec(
    '/$name/GetMyBuddy',
    connect.StreamType.unary,
    publicbuddyv1buddy.GetMyBuddyRequest.new,
    publicbuddyv1buddy.GetMyBuddyResponse.new,
  );
}
