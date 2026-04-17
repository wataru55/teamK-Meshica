// This is a generated file - do not edit.
//
// Generated from public/auth/v1/identity.proto.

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

@$core.Deprecated('Use pkceCodeChallengeMethodDescriptor instead')
const PkceCodeChallengeMethod$json = {
  '1': 'PkceCodeChallengeMethod',
  '2': [
    {'1': 'PKCE_CODE_CHALLENGE_METHOD_UNSPECIFIED', '2': 0},
    {'1': 'PKCE_CODE_CHALLENGE_METHOD_S256', '2': 1},
  ],
};

/// Descriptor for `PkceCodeChallengeMethod`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List pkceCodeChallengeMethodDescriptor = $convert.base64Decode(
    'ChdQa2NlQ29kZUNoYWxsZW5nZU1ldGhvZBIqCiZQS0NFX0NPREVfQ0hBTExFTkdFX01FVEhPRF'
    '9VTlNQRUNJRklFRBAAEiMKH1BLQ0VfQ09ERV9DSEFMTEVOR0VfTUVUSE9EX1MyNTYQAQ==');

@$core.Deprecated('Use identityDescriptor instead')
const Identity$json = {
  '1': 'Identity',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `Identity`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List identityDescriptor =
    $convert.base64Decode('CghJZGVudGl0eRIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use startLoginRequestDescriptor instead')
const StartLoginRequest$json = {
  '1': 'StartLoginRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {
      '1': 'pkce_code_challenge',
      '3': 2,
      '4': 1,
      '5': 9,
      '10': 'pkceCodeChallenge'
    },
    {
      '1': 'pkce_code_challenge_method',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.public.auth.v1.PkceCodeChallengeMethod',
      '10': 'pkceCodeChallengeMethod'
    },
  ],
};

/// Descriptor for `StartLoginRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startLoginRequestDescriptor = $convert.base64Decode(
    'ChFTdGFydExvZ2luUmVxdWVzdBIUCgVlbWFpbBgBIAEoCVIFZW1haWwSLgoTcGtjZV9jb2RlX2'
    'NoYWxsZW5nZRgCIAEoCVIRcGtjZUNvZGVDaGFsbGVuZ2USZAoacGtjZV9jb2RlX2NoYWxsZW5n'
    'ZV9tZXRob2QYAyABKA4yJy5wdWJsaWMuYXV0aC52MS5Qa2NlQ29kZUNoYWxsZW5nZU1ldGhvZF'
    'IXcGtjZUNvZGVDaGFsbGVuZ2VNZXRob2Q=');

@$core.Deprecated('Use startLoginResponseDescriptor instead')
const StartLoginResponse$json = {
  '1': 'StartLoginResponse',
  '2': [
    {
      '1': 'authorization_url',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'authorizationUrl'
    },
    {'1': 'token_endpoint', '3': 2, '4': 1, '5': 9, '10': 'tokenEndpoint'},
  ],
};

/// Descriptor for `StartLoginResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startLoginResponseDescriptor = $convert.base64Decode(
    'ChJTdGFydExvZ2luUmVzcG9uc2USKwoRYXV0aG9yaXphdGlvbl91cmwYASABKAlSEGF1dGhvcm'
    'l6YXRpb25VcmwSJQoOdG9rZW5fZW5kcG9pbnQYAiABKAlSDXRva2VuRW5kcG9pbnQ=');

@$core.Deprecated('Use completeLoginRequestDescriptor instead')
const CompleteLoginRequest$json = {
  '1': 'CompleteLoginRequest',
  '2': [
    {'1': 'id_token', '3': 1, '4': 1, '5': 9, '10': 'idToken'},
    {'1': 'access_token', '3': 2, '4': 1, '5': 9, '10': 'accessToken'},
    {'1': 'refresh_token', '3': 3, '4': 1, '5': 9, '10': 'refreshToken'},
  ],
};

/// Descriptor for `CompleteLoginRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completeLoginRequestDescriptor = $convert.base64Decode(
    'ChRDb21wbGV0ZUxvZ2luUmVxdWVzdBIZCghpZF90b2tlbhgBIAEoCVIHaWRUb2tlbhIhCgxhY2'
    'Nlc3NfdG9rZW4YAiABKAlSC2FjY2Vzc1Rva2VuEiMKDXJlZnJlc2hfdG9rZW4YAyABKAlSDHJl'
    'ZnJlc2hUb2tlbg==');

@$core.Deprecated('Use completeLoginResponseDescriptor instead')
const CompleteLoginResponse$json = {
  '1': 'CompleteLoginResponse',
  '2': [
    {
      '1': 'identity',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.auth.v1.Identity',
      '10': 'identity'
    },
    {'1': 'bearer_token', '3': 2, '4': 1, '5': 9, '10': 'bearerToken'},
    {
      '1': 'bearer_token_expires_at_unix_ms',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'bearerTokenExpiresAtUnixMs'
    },
  ],
};

/// Descriptor for `CompleteLoginResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completeLoginResponseDescriptor = $convert.base64Decode(
    'ChVDb21wbGV0ZUxvZ2luUmVzcG9uc2USNAoIaWRlbnRpdHkYASABKAsyGC5wdWJsaWMuYXV0aC'
    '52MS5JZGVudGl0eVIIaWRlbnRpdHkSIQoMYmVhcmVyX3Rva2VuGAIgASgJUgtiZWFyZXJUb2tl'
    'bhJDCh9iZWFyZXJfdG9rZW5fZXhwaXJlc19hdF91bml4X21zGAMgASgDUhpiZWFyZXJUb2tlbk'
    'V4cGlyZXNBdFVuaXhNcw==');

const $core.Map<$core.String, $core.dynamic> IdentityServiceBase$json = {
  '1': 'IdentityService',
  '2': [
    {
      '1': 'StartLogin',
      '2': '.public.auth.v1.StartLoginRequest',
      '3': '.public.auth.v1.StartLoginResponse'
    },
    {
      '1': 'CompleteLogin',
      '2': '.public.auth.v1.CompleteLoginRequest',
      '3': '.public.auth.v1.CompleteLoginResponse'
    },
  ],
};

@$core.Deprecated('Use identityServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    IdentityServiceBase$messageJson = {
  '.public.auth.v1.StartLoginRequest': StartLoginRequest$json,
  '.public.auth.v1.StartLoginResponse': StartLoginResponse$json,
  '.public.auth.v1.CompleteLoginRequest': CompleteLoginRequest$json,
  '.public.auth.v1.CompleteLoginResponse': CompleteLoginResponse$json,
  '.public.auth.v1.Identity': Identity$json,
};

/// Descriptor for `IdentityService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List identityServiceDescriptor = $convert.base64Decode(
    'Cg9JZGVudGl0eVNlcnZpY2USUwoKU3RhcnRMb2dpbhIhLnB1YmxpYy5hdXRoLnYxLlN0YXJ0TG'
    '9naW5SZXF1ZXN0GiIucHVibGljLmF1dGgudjEuU3RhcnRMb2dpblJlc3BvbnNlElwKDUNvbXBs'
    'ZXRlTG9naW4SJC5wdWJsaWMuYXV0aC52MS5Db21wbGV0ZUxvZ2luUmVxdWVzdBolLnB1YmxpYy'
    '5hdXRoLnYxLkNvbXBsZXRlTG9naW5SZXNwb25zZQ==');
