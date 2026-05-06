// This is a generated file - do not edit.
//
// Generated from public/admin/v1/admin.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use organizationDescriptor instead')
const Organization$json = {
  '1': 'Organization',
  '2': [
    {'1': 'organization_id', '3': 1, '4': 1, '5': 9, '10': 'organizationId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `Organization`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List organizationDescriptor = $convert.base64Decode(
    'CgxPcmdhbml6YXRpb24SJwoPb3JnYW5pemF0aW9uX2lkGAEgASgJUg5vcmdhbml6YXRpb25JZB'
    'ISCgRuYW1lGAIgASgJUgRuYW1l');

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
    {
      '1': 'organization',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.public.admin.v1.Organization',
      '10': 'organization'
    },
    {'1': 'is_active', '3': 5, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhQKBWVtYWlsGAMgAS'
    'gJUgVlbWFpbBJBCgxvcmdhbml6YXRpb24YBCABKAsyHS5wdWJsaWMuYWRtaW4udjEuT3JnYW5p'
    'emF0aW9uUgxvcmdhbml6YXRpb24SGwoJaXNfYWN0aXZlGAUgASgIUghpc0FjdGl2ZQ==');

@$core.Deprecated('Use updateUserActivationRequestDescriptor instead')
const UpdateUserActivationRequest$json = {
  '1': 'UpdateUserActivationRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'is_active', '3': 2, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `UpdateUserActivationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserActivationRequestDescriptor =
    $convert.base64Decode(
        'ChtVcGRhdGVVc2VyQWN0aXZhdGlvblJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEh'
        'sKCWlzX2FjdGl2ZRgCIAEoCFIIaXNBY3RpdmU=');

@$core.Deprecated('Use updateUserActivationResponseDescriptor instead')
const UpdateUserActivationResponse$json = {
  '1': 'UpdateUserActivationResponse',
};

/// Descriptor for `UpdateUserActivationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserActivationResponseDescriptor =
    $convert.base64Decode('ChxVcGRhdGVVc2VyQWN0aXZhdGlvblJlc3BvbnNl');

@$core.Deprecated('Use deactivateUserRequestDescriptor instead')
const DeactivateUserRequest$json = {
  '1': 'DeactivateUserRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `DeactivateUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deactivateUserRequestDescriptor =
    $convert.base64Decode(
        'ChVEZWFjdGl2YXRlVXNlclJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use deactivateUserResponseDescriptor instead')
const DeactivateUserResponse$json = {
  '1': 'DeactivateUserResponse',
};

/// Descriptor for `DeactivateUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deactivateUserResponseDescriptor =
    $convert.base64Decode('ChZEZWFjdGl2YXRlVXNlclJlc3BvbnNl');

@$core.Deprecated('Use listUsersRequestDescriptor instead')
const ListUsersRequest$json = {
  '1': 'ListUsersRequest',
};

/// Descriptor for `ListUsersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUsersRequestDescriptor =
    $convert.base64Decode('ChBMaXN0VXNlcnNSZXF1ZXN0');

@$core.Deprecated('Use listUsersResponseDescriptor instead')
const ListUsersResponse$json = {
  '1': 'ListUsersResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.public.admin.v1.User',
      '10': 'users'
    },
  ],
};

/// Descriptor for `ListUsersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUsersResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0VXNlcnNSZXNwb25zZRIrCgV1c2VycxgBIAMoCzIVLnB1YmxpYy5hZG1pbi52MS5Vc2'
    'VyUgV1c2Vycw==');

@$core.Deprecated('Use searchUsersRequestDescriptor instead')
const SearchUsersRequest$json = {
  '1': 'SearchUsersRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'userId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'email'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'name'},
  ],
  '8': [
    {'1': 'search'},
  ],
};

/// Descriptor for `SearchUsersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchUsersRequestDescriptor = $convert.base64Decode(
    'ChJTZWFyY2hVc2Vyc1JlcXVlc3QSGQoHdXNlcl9pZBgBIAEoCUgAUgZ1c2VySWQSFgoFZW1haW'
    'wYAiABKAlIAFIFZW1haWwSFAoEbmFtZRgDIAEoCUgAUgRuYW1lQggKBnNlYXJjaA==');

@$core.Deprecated('Use searchUsersResponseDescriptor instead')
const SearchUsersResponse$json = {
  '1': 'SearchUsersResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.public.admin.v1.User',
      '10': 'users'
    },
  ],
};

/// Descriptor for `SearchUsersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchUsersResponseDescriptor = $convert.base64Decode(
    'ChNTZWFyY2hVc2Vyc1Jlc3BvbnNlEisKBXVzZXJzGAEgAygLMhUucHVibGljLmFkbWluLnYxLl'
    'VzZXJSBXVzZXJz');

const $core.Map<$core.String, $core.dynamic> AdminServiceBase$json = {
  '1': 'AdminService',
  '2': [
    {
      '1': 'UpdateUserActivation',
      '2': '.public.admin.v1.UpdateUserActivationRequest',
      '3': '.public.admin.v1.UpdateUserActivationResponse'
    },
    {
      '1': 'ListUsers',
      '2': '.public.admin.v1.ListUsersRequest',
      '3': '.public.admin.v1.ListUsersResponse'
    },
    {
      '1': 'SearchUsers',
      '2': '.public.admin.v1.SearchUsersRequest',
      '3': '.public.admin.v1.SearchUsersResponse'
    },
  ],
};

@$core.Deprecated('Use adminServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    AdminServiceBase$messageJson = {
  '.public.admin.v1.UpdateUserActivationRequest':
      UpdateUserActivationRequest$json,
  '.public.admin.v1.UpdateUserActivationResponse':
      UpdateUserActivationResponse$json,
  '.public.admin.v1.ListUsersRequest': ListUsersRequest$json,
  '.public.admin.v1.ListUsersResponse': ListUsersResponse$json,
  '.public.admin.v1.User': User$json,
  '.public.admin.v1.Organization': Organization$json,
  '.public.admin.v1.SearchUsersRequest': SearchUsersRequest$json,
  '.public.admin.v1.SearchUsersResponse': SearchUsersResponse$json,
};

/// Descriptor for `AdminService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List adminServiceDescriptor = $convert.base64Decode(
    'CgxBZG1pblNlcnZpY2UScwoUVXBkYXRlVXNlckFjdGl2YXRpb24SLC5wdWJsaWMuYWRtaW4udj'
    'EuVXBkYXRlVXNlckFjdGl2YXRpb25SZXF1ZXN0Gi0ucHVibGljLmFkbWluLnYxLlVwZGF0ZVVz'
    'ZXJBY3RpdmF0aW9uUmVzcG9uc2USUgoJTGlzdFVzZXJzEiEucHVibGljLmFkbWluLnYxLkxpc3'
    'RVc2Vyc1JlcXVlc3QaIi5wdWJsaWMuYWRtaW4udjEuTGlzdFVzZXJzUmVzcG9uc2USWAoLU2Vh'
    'cmNoVXNlcnMSIy5wdWJsaWMuYWRtaW4udjEuU2VhcmNoVXNlcnNSZXF1ZXN0GiQucHVibGljLm'
    'FkbWluLnYxLlNlYXJjaFVzZXJzUmVzcG9uc2U=');
