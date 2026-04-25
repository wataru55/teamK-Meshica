//
//  Generated code. Do not modify.
//  source: public/admin/v1/admin.proto
//

import "package:connectrpc/connect.dart" as connect;
import "admin.pb.dart" as publicadminv1admin;

abstract final class AdminService {
  /// Fully-qualified name of the AdminService service.
  static const name = 'public.admin.v1.AdminService';

  static const activateUser = connect.Spec(
    '/$name/ActivateUser',
    connect.StreamType.unary,
    publicadminv1admin.ActivateUserRequest.new,
    publicadminv1admin.ActivateUserResponse.new,
  );

  static const deactivateUser = connect.Spec(
    '/$name/DeactivateUser',
    connect.StreamType.unary,
    publicadminv1admin.DeactivateUserRequest.new,
    publicadminv1admin.DeactivateUserResponse.new,
  );

  static const getAllUsers = connect.Spec(
    '/$name/GetAllUsers',
    connect.StreamType.unary,
    publicadminv1admin.GetAllUsersRequest.new,
    publicadminv1admin.GetAllUsersResponse.new,
  );

  /// 完全一致検索
  static const searchUsers = connect.Spec(
    '/$name/SearchUsers',
    connect.StreamType.unary,
    publicadminv1admin.SearchUsersRequest.new,
    publicadminv1admin.SearchUsersResponse.new,
  );
}
