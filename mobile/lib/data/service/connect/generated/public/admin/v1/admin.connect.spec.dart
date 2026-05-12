//
//  Generated code. Do not modify.
//  source: public/admin/v1/admin.proto
//

import "package:connectrpc/connect.dart" as connect;
import "admin.pb.dart" as publicadminv1admin;

abstract final class AdminService {
  /// Fully-qualified name of the AdminService service.
  static const name = 'public.admin.v1.AdminService';

  static const updateUserActivation = connect.Spec(
    '/$name/UpdateUserActivation',
    connect.StreamType.unary,
    publicadminv1admin.UpdateUserActivationRequest.new,
    publicadminv1admin.UpdateUserActivationResponse.new,
  );

  static const listUsers = connect.Spec(
    '/$name/ListUsers',
    connect.StreamType.unary,
    publicadminv1admin.ListUsersRequest.new,
    publicadminv1admin.ListUsersResponse.new,
  );

  /// 完全一致検索
  static const searchUsers = connect.Spec(
    '/$name/SearchUsers',
    connect.StreamType.unary,
    publicadminv1admin.SearchUsersRequest.new,
    publicadminv1admin.SearchUsersResponse.new,
  );
}
