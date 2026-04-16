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

import 'package:protobuf/well_known_types/google/protobuf/empty.pbjson.dart'
    as $1;

import 'organization.pbjson.dart' as $0;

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
      '1': 'organization',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.Organization',
      '10': 'organization'
    },
  ],
  '8': [
    {'1': '_avatar_path'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBISCgRuYW1lGAIgASgJUgRuYW1lEhAKA2'
    'JpbxgDIAEoCVIDYmlvEiQKC2F2YXRhcl9wYXRoGAQgASgJSABSCmF2YXRhclBhdGiIAQESRQoM'
    'b3JnYW5pemF0aW9uGAUgASgLMiEucHVibGljLmNvbW11bml0eS52MS5Pcmdhbml6YXRpb25SDG'
    '9yZ2FuaXphdGlvbkIOCgxfYXZhdGFyX3BhdGg=');

const $core.Map<$core.String, $core.dynamic> UserServiceBase$json = {
  '1': 'UserService',
  '2': [
    {
      '1': 'UpdateMyProfile',
      '2': '.public.community.v1.UpdateMyProfileRequest',
      '3': '.google.protobuf.Empty'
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
  '.google.protobuf.Empty': $1.Empty$json,
  '.public.community.v1.GetUserProfileRequest': GetUserProfileRequest$json,
  '.public.community.v1.GetUserProfileResponse': GetUserProfileResponse$json,
  '.public.community.v1.User': User$json,
  '.public.community.v1.Organization': $0.Organization$json,
};

/// Descriptor for `UserService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List userServiceDescriptor = $convert.base64Decode(
    'CgtVc2VyU2VydmljZRJWCg9VcGRhdGVNeVByb2ZpbGUSKy5wdWJsaWMuY29tbXVuaXR5LnYxLl'
    'VwZGF0ZU15UHJvZmlsZVJlcXVlc3QaFi5nb29nbGUucHJvdG9idWYuRW1wdHkSaQoOR2V0VXNl'
    'clByb2ZpbGUSKi5wdWJsaWMuY29tbXVuaXR5LnYxLkdldFVzZXJQcm9maWxlUmVxdWVzdBorLn'
    'B1YmxpYy5jb21tdW5pdHkudjEuR2V0VXNlclByb2ZpbGVSZXNwb25zZQ==');
