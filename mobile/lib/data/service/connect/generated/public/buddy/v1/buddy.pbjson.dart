// This is a generated file - do not edit.
//
// Generated from public/buddy/v1/buddy.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use buddyDescriptor instead')
const Buddy$json = {
  '1': 'Buddy',
  '2': [
    {
      '1': 'buddy_id',
      '3': 1,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'buddyId',
      '17': true
    },
    {
      '1': 'buddy_user_id',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'buddyUserId',
      '17': true
    },
  ],
  '8': [
    {'1': '_buddy_id'},
    {'1': '_buddy_user_id'},
  ],
};

/// Descriptor for `Buddy`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List buddyDescriptor = $convert.base64Decode(
    'CgVCdWRkeRIeCghidWRkeV9pZBgBIAEoCUgAUgdidWRkeUlkiAEBEicKDWJ1ZGR5X3VzZXJfaW'
    'QYAiABKAlIAVILYnVkZHlVc2VySWSIAQFCCwoJX2J1ZGR5X2lkQhAKDl9idWRkeV91c2VyX2lk');

@$core.Deprecated('Use createBuddyRequestDescriptor instead')
const CreateBuddyRequest$json = {
  '1': 'CreateBuddyRequest',
  '2': [
    {'1': 'buddy_user_id', '3': 1, '4': 1, '5': 9, '10': 'buddyUserId'},
  ],
};

/// Descriptor for `CreateBuddyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createBuddyRequestDescriptor = $convert.base64Decode(
    'ChJDcmVhdGVCdWRkeVJlcXVlc3QSIgoNYnVkZHlfdXNlcl9pZBgBIAEoCVILYnVkZHlVc2VySW'
    'Q=');

@$core.Deprecated('Use createBuddyResponseDescriptor instead')
const CreateBuddyResponse$json = {
  '1': 'CreateBuddyResponse',
  '2': [
    {
      '1': 'buddy',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.buddy.v1.Buddy',
      '9': 0,
      '10': 'buddy',
      '17': true
    },
  ],
  '8': [
    {'1': '_buddy'},
  ],
};

/// Descriptor for `CreateBuddyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createBuddyResponseDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVCdWRkeVJlc3BvbnNlEjEKBWJ1ZGR5GAEgASgLMhYucHVibGljLmJ1ZGR5LnYxLk'
    'J1ZGR5SABSBWJ1ZGR5iAEBQggKBl9idWRkeQ==');

@$core.Deprecated('Use deleteMyBuddyRequestDescriptor instead')
const DeleteMyBuddyRequest$json = {
  '1': 'DeleteMyBuddyRequest',
};

/// Descriptor for `DeleteMyBuddyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMyBuddyRequestDescriptor =
    $convert.base64Decode('ChREZWxldGVNeUJ1ZGR5UmVxdWVzdA==');

@$core.Deprecated('Use deleteMyBuddyResponseDescriptor instead')
const DeleteMyBuddyResponse$json = {
  '1': 'DeleteMyBuddyResponse',
};

/// Descriptor for `DeleteMyBuddyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMyBuddyResponseDescriptor =
    $convert.base64Decode('ChVEZWxldGVNeUJ1ZGR5UmVzcG9uc2U=');

@$core.Deprecated('Use getMyBuddyRequestDescriptor instead')
const GetMyBuddyRequest$json = {
  '1': 'GetMyBuddyRequest',
};

/// Descriptor for `GetMyBuddyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMyBuddyRequestDescriptor =
    $convert.base64Decode('ChFHZXRNeUJ1ZGR5UmVxdWVzdA==');

@$core.Deprecated('Use getMyBuddyResponseDescriptor instead')
const GetMyBuddyResponse$json = {
  '1': 'GetMyBuddyResponse',
  '2': [
    {
      '1': 'has_buddy',
      '3': 1,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'hasBuddy',
      '17': true
    },
    {
      '1': 'buddy',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.public.buddy.v1.Buddy',
      '9': 1,
      '10': 'buddy',
      '17': true
    },
  ],
  '8': [
    {'1': '_has_buddy'},
    {'1': '_buddy'},
  ],
};

/// Descriptor for `GetMyBuddyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMyBuddyResponseDescriptor = $convert.base64Decode(
    'ChJHZXRNeUJ1ZGR5UmVzcG9uc2USIAoJaGFzX2J1ZGR5GAEgASgISABSCGhhc0J1ZGR5iAEBEj'
    'EKBWJ1ZGR5GAIgASgLMhYucHVibGljLmJ1ZGR5LnYxLkJ1ZGR5SAFSBWJ1ZGR5iAEBQgwKCl9o'
    'YXNfYnVkZHlCCAoGX2J1ZGR5');

const $core.Map<$core.String, $core.dynamic> BuddyServiceBase$json = {
  '1': 'BuddyService',
  '2': [
    {
      '1': 'CreateBuddy',
      '2': '.public.buddy.v1.CreateBuddyRequest',
      '3': '.public.buddy.v1.CreateBuddyResponse'
    },
    {
      '1': 'DeleteMyBuddy',
      '2': '.public.buddy.v1.DeleteMyBuddyRequest',
      '3': '.public.buddy.v1.DeleteMyBuddyResponse'
    },
    {
      '1': 'GetMyBuddy',
      '2': '.public.buddy.v1.GetMyBuddyRequest',
      '3': '.public.buddy.v1.GetMyBuddyResponse'
    },
  ],
};

@$core.Deprecated('Use buddyServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    BuddyServiceBase$messageJson = {
  '.public.buddy.v1.CreateBuddyRequest': CreateBuddyRequest$json,
  '.public.buddy.v1.CreateBuddyResponse': CreateBuddyResponse$json,
  '.public.buddy.v1.Buddy': Buddy$json,
  '.public.buddy.v1.DeleteMyBuddyRequest': DeleteMyBuddyRequest$json,
  '.public.buddy.v1.DeleteMyBuddyResponse': DeleteMyBuddyResponse$json,
  '.public.buddy.v1.GetMyBuddyRequest': GetMyBuddyRequest$json,
  '.public.buddy.v1.GetMyBuddyResponse': GetMyBuddyResponse$json,
};

/// Descriptor for `BuddyService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List buddyServiceDescriptor = $convert.base64Decode(
    'CgxCdWRkeVNlcnZpY2USWAoLQ3JlYXRlQnVkZHkSIy5wdWJsaWMuYnVkZHkudjEuQ3JlYXRlQn'
    'VkZHlSZXF1ZXN0GiQucHVibGljLmJ1ZGR5LnYxLkNyZWF0ZUJ1ZGR5UmVzcG9uc2USXgoNRGVs'
    'ZXRlTXlCdWRkeRIlLnB1YmxpYy5idWRkeS52MS5EZWxldGVNeUJ1ZGR5UmVxdWVzdBomLnB1Ym'
    'xpYy5idWRkeS52MS5EZWxldGVNeUJ1ZGR5UmVzcG9uc2USVQoKR2V0TXlCdWRkeRIiLnB1Ymxp'
    'Yy5idWRkeS52MS5HZXRNeUJ1ZGR5UmVxdWVzdBojLnB1YmxpYy5idWRkeS52MS5HZXRNeUJ1ZG'
    'R5UmVzcG9uc2U=');
