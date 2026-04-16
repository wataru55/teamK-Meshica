// This is a generated file - do not edit.
//
// Generated from public/user_social/v1/user_social.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

import 'package:protobuf/well_known_types/google/protobuf/empty.pbjson.dart'
    as $0;

@$core.Deprecated('Use updateMyProfileRequestDescriptor instead')
const UpdateMyProfileRequest$json = {
  '1': 'UpdateMyProfileRequest',
  '2': [
    {'1': 'bio', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'bio', '17': true},
    {
      '1': 'avatar_path',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'avatarPath',
      '17': true
    },
  ],
  '8': [
    {'1': '_bio'},
    {'1': '_avatar_path'},
  ],
};

/// Descriptor for `UpdateMyProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMyProfileRequestDescriptor = $convert.base64Decode(
    'ChZVcGRhdGVNeVByb2ZpbGVSZXF1ZXN0EhUKA2JpbxgBIAEoCUgAUgNiaW+IAQESJAoLYXZhdG'
    'FyX3BhdGgYAiABKAlIAVIKYXZhdGFyUGF0aIgBAUIGCgRfYmlvQg4KDF9hdmF0YXJfcGF0aA==');

@$core.Deprecated('Use getUserProfileRequestDescriptor instead')
const GetUserProfileRequest$json = {
  '1': 'GetUserProfileRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetUserProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserProfileRequestDescriptor =
    $convert.base64Decode(
        'ChVHZXRVc2VyUHJvZmlsZVJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use getUserProfileResponseDescriptor instead')
const GetUserProfileResponse$json = {
  '1': 'GetUserProfileResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'bio', '3': 3, '4': 1, '5': 9, '10': 'bio'},
    {
      '1': 'avatar_path',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'avatarPath',
      '17': true
    },
    {
      '1': 'org',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.public.user_social.v1.Org',
      '10': 'org'
    },
    {'1': 'is_login_user', '3': 6, '4': 1, '5': 8, '10': 'isLoginUser'},
  ],
  '8': [
    {'1': '_avatar_path'},
  ],
};

/// Descriptor for `GetUserProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserProfileResponseDescriptor = $convert.base64Decode(
    'ChZHZXRVc2VyUHJvZmlsZVJlc3BvbnNlEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBISCgRuYW'
    '1lGAIgASgJUgRuYW1lEhAKA2JpbxgDIAEoCVIDYmlvEiQKC2F2YXRhcl9wYXRoGAQgASgJSABS'
    'CmF2YXRhclBhdGiIAQESLAoDb3JnGAUgASgLMhoucHVibGljLnVzZXJfc29jaWFsLnYxLk9yZ1'
    'IDb3JnEiIKDWlzX2xvZ2luX3VzZXIYBiABKAhSC2lzTG9naW5Vc2VyQg4KDF9hdmF0YXJfcGF0'
    'aA==');

@$core.Deprecated('Use orgDescriptor instead')
const Org$json = {
  '1': 'Org',
  '2': [
    {'1': 'org_name', '3': 1, '4': 1, '5': 9, '10': 'orgName'},
    {'1': 'departments', '3': 2, '4': 3, '5': 9, '10': 'departments'},
  ],
};

/// Descriptor for `Org`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orgDescriptor = $convert.base64Decode(
    'CgNPcmcSGQoIb3JnX25hbWUYASABKAlSB29yZ05hbWUSIAoLZGVwYXJ0bWVudHMYAiADKAlSC2'
    'RlcGFydG1lbnRz');

const $core.Map<$core.String, $core.dynamic> UserSocialServiceBase$json = {
  '1': 'UserSocialService',
  '2': [
    {
      '1': 'UpdateMyProfile',
      '2': '.public.user_social.v1.UpdateMyProfileRequest',
      '3': '.google.protobuf.Empty'
    },
    {
      '1': 'GetUserProfile',
      '2': '.public.user_social.v1.GetUserProfileRequest',
      '3': '.public.user_social.v1.GetUserProfileResponse'
    },
  ],
};

@$core.Deprecated('Use userSocialServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    UserSocialServiceBase$messageJson = {
  '.public.user_social.v1.UpdateMyProfileRequest': UpdateMyProfileRequest$json,
  '.google.protobuf.Empty': $0.Empty$json,
  '.public.user_social.v1.GetUserProfileRequest': GetUserProfileRequest$json,
  '.public.user_social.v1.GetUserProfileResponse': GetUserProfileResponse$json,
  '.public.user_social.v1.Org': Org$json,
};

/// Descriptor for `UserSocialService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List userSocialServiceDescriptor = $convert.base64Decode(
    'ChFVc2VyU29jaWFsU2VydmljZRJYCg9VcGRhdGVNeVByb2ZpbGUSLS5wdWJsaWMudXNlcl9zb2'
    'NpYWwudjEuVXBkYXRlTXlQcm9maWxlUmVxdWVzdBoWLmdvb2dsZS5wcm90b2J1Zi5FbXB0eRJt'
    'Cg5HZXRVc2VyUHJvZmlsZRIsLnB1YmxpYy51c2VyX3NvY2lhbC52MS5HZXRVc2VyUHJvZmlsZV'
    'JlcXVlc3QaLS5wdWJsaWMudXNlcl9zb2NpYWwudjEuR2V0VXNlclByb2ZpbGVSZXNwb25zZQ==');
