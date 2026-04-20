// This is a generated file - do not edit.
//
// Generated from public/community/v1/user.proto.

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

import 'organization.pbjson.dart' as $0;

@$core.Deprecated('Use updateMyProfileRequestDescriptor instead')
const UpdateMyProfileRequest$json = {
  '1': 'UpdateMyProfileRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'name', '17': true},
    {'1': 'bio', '3': 2, '4': 1, '5': 9, '9': 1, '10': 'bio', '17': true},
  ],
  '8': [
    {'1': '_name'},
    {'1': '_bio'},
  ],
};

/// Descriptor for `UpdateMyProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMyProfileRequestDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVNeVByb2ZpbGVSZXF1ZXN0EhcKBG5hbWUYASABKAlIAFIEbmFtZYgBARIVCgNiaW'
        '8YAiABKAlIAVIDYmlviAEBQgcKBV9uYW1lQgYKBF9iaW8=');

@$core.Deprecated('Use updateMyProfileResponseDescriptor instead')
const UpdateMyProfileResponse$json = {
  '1': 'UpdateMyProfileResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.User',
      '10': 'user'
    },
  ],
};

/// Descriptor for `UpdateMyProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMyProfileResponseDescriptor =
    $convert.base64Decode(
        'ChdVcGRhdGVNeVByb2ZpbGVSZXNwb25zZRItCgR1c2VyGAEgASgLMhkucHVibGljLmNvbW11bm'
        'l0eS52MS5Vc2VyUgR1c2Vy');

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
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.User',
      '10': 'user'
    },
    {'1': 'is_login_user', '3': 2, '4': 1, '5': 8, '10': 'isLoginUser'},
  ],
};

/// Descriptor for `GetUserProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserProfileResponseDescriptor = $convert.base64Decode(
    'ChZHZXRVc2VyUHJvZmlsZVJlc3BvbnNlEi0KBHVzZXIYASABKAsyGS5wdWJsaWMuY29tbXVuaX'
    'R5LnYxLlVzZXJSBHVzZXISIgoNaXNfbG9naW5fdXNlchgCIAEoCFILaXNMb2dpblVzZXI=');

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'bio', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'bio', '17': true},
    {
      '1': 'avatar_path',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'avatarPath',
      '17': true
    },
    {
      '1': 'organization',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.Organization',
      '10': 'organization'
    },
  ],
  '8': [
    {'1': '_bio'},
    {'1': '_avatar_path'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBISCgRuYW1lGAIgASgJUgRuYW1lEhUKA2'
    'JpbxgDIAEoCUgAUgNiaW+IAQESJAoLYXZhdGFyX3BhdGgYBCABKAlIAVIKYXZhdGFyUGF0aIgB'
    'ARJFCgxvcmdhbml6YXRpb24YBSABKAsyIS5wdWJsaWMuY29tbXVuaXR5LnYxLk9yZ2FuaXphdG'
    'lvblIMb3JnYW5pemF0aW9uQgYKBF9iaW9CDgoMX2F2YXRhcl9wYXRo');

const $core.Map<$core.String, $core.dynamic> UserServiceBase$json = {
  '1': 'UserService',
  '2': [
    {
      '1': 'UpdateMyProfile',
      '2': '.public.community.v1.UpdateMyProfileRequest',
      '3': '.public.community.v1.UpdateMyProfileResponse'
    },
    {
      '1': 'GetUserProfile',
      '2': '.public.community.v1.GetUserProfileRequest',
      '3': '.public.community.v1.GetUserProfileResponse'
    },
  ],
};

@$core.Deprecated('Use userServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    UserServiceBase$messageJson = {
  '.public.community.v1.UpdateMyProfileRequest': UpdateMyProfileRequest$json,
  '.public.community.v1.UpdateMyProfileResponse': UpdateMyProfileResponse$json,
  '.public.community.v1.User': User$json,
  '.public.community.v1.Organization': $0.Organization$json,
  '.public.community.v1.GetUserProfileRequest': GetUserProfileRequest$json,
  '.public.community.v1.GetUserProfileResponse': GetUserProfileResponse$json,
};

/// Descriptor for `UserService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List userServiceDescriptor = $convert.base64Decode(
    'CgtVc2VyU2VydmljZRJsCg9VcGRhdGVNeVByb2ZpbGUSKy5wdWJsaWMuY29tbXVuaXR5LnYxLl'
    'VwZGF0ZU15UHJvZmlsZVJlcXVlc3QaLC5wdWJsaWMuY29tbXVuaXR5LnYxLlVwZGF0ZU15UHJv'
    'ZmlsZVJlc3BvbnNlEmkKDkdldFVzZXJQcm9maWxlEioucHVibGljLmNvbW11bml0eS52MS5HZX'
    'RVc2VyUHJvZmlsZVJlcXVlc3QaKy5wdWJsaWMuY29tbXVuaXR5LnYxLkdldFVzZXJQcm9maWxl'
    'UmVzcG9uc2U=');
