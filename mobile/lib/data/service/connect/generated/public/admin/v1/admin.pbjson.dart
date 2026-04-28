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

@$core.Deprecated('Use departmentDescriptor instead')
const Department$json = {
  '1': 'Department',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'organization_id', '3': 2, '4': 1, '5': 9, '10': 'organizationId'},
    {
      '1': 'parent_id',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'parentId',
      '17': true
    },
    {'1': 'name', '3': 4, '4': 1, '5': 9, '10': 'name'},
  ],
  '8': [
    {'1': '_parent_id'},
  ],
};

/// Descriptor for `Department`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List departmentDescriptor = $convert.base64Decode(
    'CgpEZXBhcnRtZW50Eg4KAmlkGAEgASgJUgJpZBInCg9vcmdhbml6YXRpb25faWQYAiABKAlSDm'
    '9yZ2FuaXphdGlvbklkEiAKCXBhcmVudF9pZBgDIAEoCUgAUghwYXJlbnRJZIgBARISCgRuYW1l'
    'GAQgASgJUgRuYW1lQgwKCl9wYXJlbnRfaWQ=');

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
    {
      '1': 'departments',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.public.admin.v1.Department',
      '10': 'departments'
    },
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhQKBWVtYWlsGAMgAS'
    'gJUgVlbWFpbBJBCgxvcmdhbml6YXRpb24YBCABKAsyHS5wdWJsaWMuYWRtaW4udjEuT3JnYW5p'
    'emF0aW9uUgxvcmdhbml6YXRpb24SGwoJaXNfYWN0aXZlGAUgASgIUghpc0FjdGl2ZRI9CgtkZX'
    'BhcnRtZW50cxgGIAMoCzIbLnB1YmxpYy5hZG1pbi52MS5EZXBhcnRtZW50UgtkZXBhcnRtZW50'
    'cw==');

@$core.Deprecated('Use activateUserRequestDescriptor instead')
const ActivateUserRequest$json = {
  '1': 'ActivateUserRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `ActivateUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activateUserRequestDescriptor =
    $convert.base64Decode(
        'ChNBY3RpdmF0ZVVzZXJSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use activateUserResponseDescriptor instead')
const ActivateUserResponse$json = {
  '1': 'ActivateUserResponse',
};

/// Descriptor for `ActivateUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activateUserResponseDescriptor =
    $convert.base64Decode('ChRBY3RpdmF0ZVVzZXJSZXNwb25zZQ==');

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

@$core.Deprecated('Use getAllUsersRequestDescriptor instead')
const GetAllUsersRequest$json = {
  '1': 'GetAllUsersRequest',
};

/// Descriptor for `GetAllUsersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAllUsersRequestDescriptor =
    $convert.base64Decode('ChJHZXRBbGxVc2Vyc1JlcXVlc3Q=');

@$core.Deprecated('Use getAllUsersResponseDescriptor instead')
const GetAllUsersResponse$json = {
  '1': 'GetAllUsersResponse',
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

/// Descriptor for `GetAllUsersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAllUsersResponseDescriptor = $convert.base64Decode(
    'ChNHZXRBbGxVc2Vyc1Jlc3BvbnNlEisKBXVzZXJzGAEgAygLMhUucHVibGljLmFkbWluLnYxLl'
    'VzZXJSBXVzZXJz');

@$core.Deprecated('Use searchUsersRequestDescriptor instead')
const SearchUsersRequest$json = {
  '1': 'SearchUsersRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'email'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'name'},
  ],
  '8': [
    {'1': 'search'},
  ],
};

/// Descriptor for `SearchUsersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchUsersRequestDescriptor = $convert.base64Decode(
    'ChJTZWFyY2hVc2Vyc1JlcXVlc3QSFgoFZW1haWwYASABKAlIAFIFZW1haWwSFAoEbmFtZRgCIA'
    'EoCUgAUgRuYW1lQggKBnNlYXJjaA==');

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
      '1': 'ActivateUser',
      '2': '.public.admin.v1.ActivateUserRequest',
      '3': '.public.admin.v1.ActivateUserResponse'
    },
    {
      '1': 'DeactivateUser',
      '2': '.public.admin.v1.DeactivateUserRequest',
      '3': '.public.admin.v1.DeactivateUserResponse'
    },
    {
      '1': 'GetAllUsers',
      '2': '.public.admin.v1.GetAllUsersRequest',
      '3': '.public.admin.v1.GetAllUsersResponse'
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
  '.public.admin.v1.ActivateUserRequest': ActivateUserRequest$json,
  '.public.admin.v1.ActivateUserResponse': ActivateUserResponse$json,
  '.public.admin.v1.DeactivateUserRequest': DeactivateUserRequest$json,
  '.public.admin.v1.DeactivateUserResponse': DeactivateUserResponse$json,
  '.public.admin.v1.GetAllUsersRequest': GetAllUsersRequest$json,
  '.public.admin.v1.GetAllUsersResponse': GetAllUsersResponse$json,
  '.public.admin.v1.User': User$json,
  '.public.admin.v1.Organization': Organization$json,
  '.public.admin.v1.Department': Department$json,
  '.public.admin.v1.SearchUsersRequest': SearchUsersRequest$json,
  '.public.admin.v1.SearchUsersResponse': SearchUsersResponse$json,
};

/// Descriptor for `AdminService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List adminServiceDescriptor = $convert.base64Decode(
    'CgxBZG1pblNlcnZpY2USWwoMQWN0aXZhdGVVc2VyEiQucHVibGljLmFkbWluLnYxLkFjdGl2YX'
    'RlVXNlclJlcXVlc3QaJS5wdWJsaWMuYWRtaW4udjEuQWN0aXZhdGVVc2VyUmVzcG9uc2USYQoO'
    'RGVhY3RpdmF0ZVVzZXISJi5wdWJsaWMuYWRtaW4udjEuRGVhY3RpdmF0ZVVzZXJSZXF1ZXN0Gi'
    'cucHVibGljLmFkbWluLnYxLkRlYWN0aXZhdGVVc2VyUmVzcG9uc2USWAoLR2V0QWxsVXNlcnMS'
    'Iy5wdWJsaWMuYWRtaW4udjEuR2V0QWxsVXNlcnNSZXF1ZXN0GiQucHVibGljLmFkbWluLnYxLk'
    'dldEFsbFVzZXJzUmVzcG9uc2USWAoLU2VhcmNoVXNlcnMSIy5wdWJsaWMuYWRtaW4udjEuU2Vh'
    'cmNoVXNlcnNSZXF1ZXN0GiQucHVibGljLmFkbWluLnYxLlNlYXJjaFVzZXJzUmVzcG9uc2U=');
