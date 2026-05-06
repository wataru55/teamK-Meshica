// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/interaction.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use partyDescriptor instead')
const Party$json = {
  '1': 'Party',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'created_at_unix_ms',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'createdAtUnixMs'
    },
    {
      '1': 'updated_at_unix_ms',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'updatedAtUnixMs'
    },
  ],
};

/// Descriptor for `Party`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List partyDescriptor = $convert.base64Decode(
    'CgVQYXJ0eRIOCgJpZBgBIAEoCVICaWQSKwoSY3JlYXRlZF9hdF91bml4X21zGAIgASgDUg9jcm'
    'VhdGVkQXRVbml4TXMSKwoSdXBkYXRlZF9hdF91bml4X21zGAMgASgDUg91cGRhdGVkQXRVbml4'
    'TXM=');

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'avatar_url', '3': 3, '4': 1, '5': 9, '10': 'avatarUrl'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEh0KCmF2YXRhcl91cm'
    'wYAyABKAlSCWF2YXRhclVybA==');

@$core.Deprecated('Use messageDescriptor instead')
const Message$json = {
  '1': 'Message',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'party_id', '3': 2, '4': 1, '5': 9, '10': 'partyId'},
    {'1': 'sender_id', '3': 3, '4': 1, '5': 9, '10': 'senderId'},
    {'1': 'is_bot', '3': 5, '4': 1, '5': 8, '10': 'isBot'},
    {'1': 'content', '3': 4, '4': 1, '5': 9, '10': 'content'},
    {
      '1': 'ogp_image_url',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'ogpImageUrl',
      '17': true
    },
    {
      '1': 'ogp_image_description',
      '3': 7,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'ogpImageDescription',
      '17': true
    },
    {
      '1': 'created_at_unix_ms',
      '3': 8,
      '4': 1,
      '5': 3,
      '10': 'createdAtUnixMs'
    },
    {
      '1': 'updated_at_unix_ms',
      '3': 9,
      '4': 1,
      '5': 3,
      '10': 'updatedAtUnixMs'
    },
  ],
  '8': [
    {'1': '_ogp_image_url'},
    {'1': '_ogp_image_description'},
  ],
};

/// Descriptor for `Message`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageDescriptor = $convert.base64Decode(
    'CgdNZXNzYWdlEg4KAmlkGAEgASgJUgJpZBIZCghwYXJ0eV9pZBgCIAEoCVIHcGFydHlJZBIbCg'
    'lzZW5kZXJfaWQYAyABKAlSCHNlbmRlcklkEhUKBmlzX2JvdBgFIAEoCFIFaXNCb3QSGAoHY29u'
    'dGVudBgEIAEoCVIHY29udGVudBInCg1vZ3BfaW1hZ2VfdXJsGAYgASgJSABSC29ncEltYWdlVX'
    'JsiAEBEjcKFW9ncF9pbWFnZV9kZXNjcmlwdGlvbhgHIAEoCUgBUhNvZ3BJbWFnZURlc2NyaXB0'
    'aW9uiAEBEisKEmNyZWF0ZWRfYXRfdW5peF9tcxgIIAEoA1IPY3JlYXRlZEF0VW5peE1zEisKEn'
    'VwZGF0ZWRfYXRfdW5peF9tcxgJIAEoA1IPdXBkYXRlZEF0VW5peE1zQhAKDl9vZ3BfaW1hZ2Vf'
    'dXJsQhgKFl9vZ3BfaW1hZ2VfZGVzY3JpcHRpb24=');

@$core.Deprecated('Use partyMessageEventDescriptor instead')
const PartyMessageEvent$json = {
  '1': 'PartyMessageEvent',
  '2': [
    {
      '1': 'message',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.interaction.v1.Message',
      '10': 'message'
    },
  ],
};

/// Descriptor for `PartyMessageEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List partyMessageEventDescriptor = $convert.base64Decode(
    'ChFQYXJ0eU1lc3NhZ2VFdmVudBI4CgdtZXNzYWdlGAEgASgLMh4ucHVibGljLmludGVyYWN0aW'
    '9uLnYxLk1lc3NhZ2VSB21lc3NhZ2U=');

@$core.Deprecated('Use sendPartyMessageRequestDescriptor instead')
const SendPartyMessageRequest$json = {
  '1': 'SendPartyMessageRequest',
  '2': [
    {'1': 'party_id', '3': 1, '4': 1, '5': 9, '10': 'partyId'},
    {'1': 'content', '3': 2, '4': 1, '5': 9, '10': 'content'},
  ],
};

/// Descriptor for `SendPartyMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendPartyMessageRequestDescriptor =
    $convert.base64Decode(
        'ChdTZW5kUGFydHlNZXNzYWdlUmVxdWVzdBIZCghwYXJ0eV9pZBgBIAEoCVIHcGFydHlJZBIYCg'
        'djb250ZW50GAIgASgJUgdjb250ZW50');

@$core.Deprecated('Use sendPartyMessageResponseDescriptor instead')
const SendPartyMessageResponse$json = {
  '1': 'SendPartyMessageResponse',
  '2': [
    {
      '1': 'message',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.interaction.v1.Message',
      '10': 'message'
    },
  ],
};

/// Descriptor for `SendPartyMessageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendPartyMessageResponseDescriptor =
    $convert.base64Decode(
        'ChhTZW5kUGFydHlNZXNzYWdlUmVzcG9uc2USOAoHbWVzc2FnZRgBIAEoCzIeLnB1YmxpYy5pbn'
        'RlcmFjdGlvbi52MS5NZXNzYWdlUgdtZXNzYWdl');

@$core.Deprecated('Use partySummaryDescriptor instead')
const PartySummary$json = {
  '1': 'PartySummary',
  '2': [
    {
      '1': 'party',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.interaction.v1.Party',
      '10': 'party'
    },
    {
      '1': 'last_message',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.public.interaction.v1.Message',
      '10': 'lastMessage'
    },
  ],
};

/// Descriptor for `PartySummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List partySummaryDescriptor = $convert.base64Decode(
    'CgxQYXJ0eVN1bW1hcnkSMgoFcGFydHkYASABKAsyHC5wdWJsaWMuaW50ZXJhY3Rpb24udjEuUG'
    'FydHlSBXBhcnR5EkEKDGxhc3RfbWVzc2FnZRgCIAEoCzIeLnB1YmxpYy5pbnRlcmFjdGlvbi52'
    'MS5NZXNzYWdlUgtsYXN0TWVzc2FnZQ==');

@$core.Deprecated('Use listPartiesRequestDescriptor instead')
const ListPartiesRequest$json = {
  '1': 'ListPartiesRequest',
};

/// Descriptor for `ListPartiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPartiesRequestDescriptor =
    $convert.base64Decode('ChJMaXN0UGFydGllc1JlcXVlc3Q=');

@$core.Deprecated('Use listPartiesResponseDescriptor instead')
const ListPartiesResponse$json = {
  '1': 'ListPartiesResponse',
  '2': [
    {
      '1': 'parties',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.public.interaction.v1.PartySummary',
      '10': 'parties'
    },
  ],
};

/// Descriptor for `ListPartiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPartiesResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0UGFydGllc1Jlc3BvbnNlEj0KB3BhcnRpZXMYASADKAsyIy5wdWJsaWMuaW50ZXJhY3'
    'Rpb24udjEuUGFydHlTdW1tYXJ5UgdwYXJ0aWVz');

@$core.Deprecated('Use listPartyMessagesRequestDescriptor instead')
const ListPartyMessagesRequest$json = {
  '1': 'ListPartyMessagesRequest',
  '2': [
    {'1': 'party_id', '3': 1, '4': 1, '5': 9, '10': 'partyId'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
    {
      '1': 'before_message_id',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'beforeMessageId',
      '17': true
    },
  ],
  '8': [
    {'1': '_before_message_id'},
  ],
};

/// Descriptor for `ListPartyMessagesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPartyMessagesRequestDescriptor = $convert.base64Decode(
    'ChhMaXN0UGFydHlNZXNzYWdlc1JlcXVlc3QSGQoIcGFydHlfaWQYASABKAlSB3BhcnR5SWQSFA'
    'oFbGltaXQYAiABKAVSBWxpbWl0Ei8KEWJlZm9yZV9tZXNzYWdlX2lkGAMgASgJSABSD2JlZm9y'
    'ZU1lc3NhZ2VJZIgBAUIUChJfYmVmb3JlX21lc3NhZ2VfaWQ=');

@$core.Deprecated('Use listPartyMessagesResponseDescriptor instead')
const ListPartyMessagesResponse$json = {
  '1': 'ListPartyMessagesResponse',
  '2': [
    {
      '1': 'messages',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.public.interaction.v1.Message',
      '10': 'messages'
    },
  ],
};

/// Descriptor for `ListPartyMessagesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPartyMessagesResponseDescriptor =
    $convert.base64Decode(
        'ChlMaXN0UGFydHlNZXNzYWdlc1Jlc3BvbnNlEjoKCG1lc3NhZ2VzGAEgAygLMh4ucHVibGljLm'
        'ludGVyYWN0aW9uLnYxLk1lc3NhZ2VSCG1lc3NhZ2Vz');

@$core.Deprecated('Use listPartyParticipantsRequestDescriptor instead')
const ListPartyParticipantsRequest$json = {
  '1': 'ListPartyParticipantsRequest',
  '2': [
    {'1': 'party_id', '3': 1, '4': 1, '5': 9, '10': 'partyId'},
  ],
};

/// Descriptor for `ListPartyParticipantsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPartyParticipantsRequestDescriptor =
    $convert.base64Decode(
        'ChxMaXN0UGFydHlQYXJ0aWNpcGFudHNSZXF1ZXN0EhkKCHBhcnR5X2lkGAEgASgJUgdwYXJ0eU'
        'lk');

@$core.Deprecated('Use listPartyParticipantsResponseDescriptor instead')
const ListPartyParticipantsResponse$json = {
  '1': 'ListPartyParticipantsResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.public.interaction.v1.User',
      '10': 'users'
    },
  ],
};

/// Descriptor for `ListPartyParticipantsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPartyParticipantsResponseDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0UGFydHlQYXJ0aWNpcGFudHNSZXNwb25zZRIxCgV1c2VycxgBIAMoCzIbLnB1YmxpYy'
        '5pbnRlcmFjdGlvbi52MS5Vc2VyUgV1c2Vycw==');

@$core.Deprecated('Use subscribeMyMessageEventsRequestDescriptor instead')
const SubscribeMyMessageEventsRequest$json = {
  '1': 'SubscribeMyMessageEventsRequest',
};

/// Descriptor for `SubscribeMyMessageEventsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List subscribeMyMessageEventsRequestDescriptor =
    $convert.base64Decode('Ch9TdWJzY3JpYmVNeU1lc3NhZ2VFdmVudHNSZXF1ZXN0');

const $core.Map<$core.String, $core.dynamic> InteractionServiceBase$json = {
  '1': 'InteractionService',
  '2': [
    {
      '1': 'ListParties',
      '2': '.public.interaction.v1.ListPartiesRequest',
      '3': '.public.interaction.v1.ListPartiesResponse'
    },
    {
      '1': 'SendPartyMessage',
      '2': '.public.interaction.v1.SendPartyMessageRequest',
      '3': '.public.interaction.v1.SendPartyMessageResponse'
    },
    {
      '1': 'ListPartyMessages',
      '2': '.public.interaction.v1.ListPartyMessagesRequest',
      '3': '.public.interaction.v1.ListPartyMessagesResponse'
    },
    {
      '1': 'ListPartyParticipants',
      '2': '.public.interaction.v1.ListPartyParticipantsRequest',
      '3': '.public.interaction.v1.ListPartyParticipantsResponse'
    },
    {
      '1': 'SubscribeMyMessageEvents',
      '2': '.public.interaction.v1.SubscribeMyMessageEventsRequest',
      '3': '.public.interaction.v1.PartyMessageEvent',
      '6': true
    },
  ],
};

@$core.Deprecated('Use interactionServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    InteractionServiceBase$messageJson = {
  '.public.interaction.v1.ListPartiesRequest': ListPartiesRequest$json,
  '.public.interaction.v1.ListPartiesResponse': ListPartiesResponse$json,
  '.public.interaction.v1.PartySummary': PartySummary$json,
  '.public.interaction.v1.Party': Party$json,
  '.public.interaction.v1.Message': Message$json,
  '.public.interaction.v1.SendPartyMessageRequest':
      SendPartyMessageRequest$json,
  '.public.interaction.v1.SendPartyMessageResponse':
      SendPartyMessageResponse$json,
  '.public.interaction.v1.ListPartyMessagesRequest':
      ListPartyMessagesRequest$json,
  '.public.interaction.v1.ListPartyMessagesResponse':
      ListPartyMessagesResponse$json,
  '.public.interaction.v1.ListPartyParticipantsRequest':
      ListPartyParticipantsRequest$json,
  '.public.interaction.v1.ListPartyParticipantsResponse':
      ListPartyParticipantsResponse$json,
  '.public.interaction.v1.User': User$json,
  '.public.interaction.v1.SubscribeMyMessageEventsRequest':
      SubscribeMyMessageEventsRequest$json,
  '.public.interaction.v1.PartyMessageEvent': PartyMessageEvent$json,
};

/// Descriptor for `InteractionService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List interactionServiceDescriptor = $convert.base64Decode(
    'ChJJbnRlcmFjdGlvblNlcnZpY2USZAoLTGlzdFBhcnRpZXMSKS5wdWJsaWMuaW50ZXJhY3Rpb2'
    '4udjEuTGlzdFBhcnRpZXNSZXF1ZXN0GioucHVibGljLmludGVyYWN0aW9uLnYxLkxpc3RQYXJ0'
    'aWVzUmVzcG9uc2UScwoQU2VuZFBhcnR5TWVzc2FnZRIuLnB1YmxpYy5pbnRlcmFjdGlvbi52MS'
    '5TZW5kUGFydHlNZXNzYWdlUmVxdWVzdBovLnB1YmxpYy5pbnRlcmFjdGlvbi52MS5TZW5kUGFy'
    'dHlNZXNzYWdlUmVzcG9uc2USdgoRTGlzdFBhcnR5TWVzc2FnZXMSLy5wdWJsaWMuaW50ZXJhY3'
    'Rpb24udjEuTGlzdFBhcnR5TWVzc2FnZXNSZXF1ZXN0GjAucHVibGljLmludGVyYWN0aW9uLnYx'
    'Lkxpc3RQYXJ0eU1lc3NhZ2VzUmVzcG9uc2USggEKFUxpc3RQYXJ0eVBhcnRpY2lwYW50cxIzLn'
    'B1YmxpYy5pbnRlcmFjdGlvbi52MS5MaXN0UGFydHlQYXJ0aWNpcGFudHNSZXF1ZXN0GjQucHVi'
    'bGljLmludGVyYWN0aW9uLnYxLkxpc3RQYXJ0eVBhcnRpY2lwYW50c1Jlc3BvbnNlEn4KGFN1Yn'
    'NjcmliZU15TWVzc2FnZUV2ZW50cxI2LnB1YmxpYy5pbnRlcmFjdGlvbi52MS5TdWJzY3JpYmVN'
    'eU1lc3NhZ2VFdmVudHNSZXF1ZXN0GigucHVibGljLmludGVyYWN0aW9uLnYxLlBhcnR5TWVzc2'
    'FnZUV2ZW50MAE=');
