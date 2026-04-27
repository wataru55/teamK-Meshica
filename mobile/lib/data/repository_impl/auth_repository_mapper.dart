import 'package:meshica_mobile_app/data/service/connect/generated/public/auth/v1/identity.pb.dart'
    as identity_pb;
import 'package:meshica_mobile_app/domain/model/auth_identity.dart';

extension AuthIdentityMapper on identity_pb.Identity {
  AuthIdentity toAuthIdentity() {
    return AuthIdentity(userId: userId);
  }
}
