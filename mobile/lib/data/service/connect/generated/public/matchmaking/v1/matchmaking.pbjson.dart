// This is a generated file - do not edit.
//
// Generated from public/matchmaking/v1/matchmaking.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

import '../../../google/protobuf/timestamp.pbjson.dart' as $0;

@$core.Deprecated('Use matchmakingStatusDescriptor instead')
const MatchmakingStatus$json = {
  '1': 'MatchmakingStatus',
  '2': [
    {'1': 'MATCHMAKING_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'MATCHMAKING_STATUS_NONE', '2': 1},
    {'1': 'MATCHMAKING_STATUS_WAITING', '2': 2},
  ],
};

/// Descriptor for `MatchmakingStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List matchmakingStatusDescriptor = $convert.base64Decode(
    'ChFNYXRjaG1ha2luZ1N0YXR1cxIiCh5NQVRDSE1BS0lOR19TVEFUVVNfVU5TUEVDSUZJRUQQAB'
    'IbChdNQVRDSE1BS0lOR19TVEFUVVNfTk9ORRABEh4KGk1BVENITUFLSU5HX1NUQVRVU19XQUlU'
    'SU5HEAI=');

@$core.Deprecated('Use buddyStatusDescriptor instead')
const BuddyStatus$json = {
  '1': 'BuddyStatus',
  '2': [
    {'1': 'BUDDY_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'BUDDY_STATUS_NONE', '2': 1},
    {'1': 'BUDDY_STATUS_FAILED', '2': 2},
    {'1': 'BUDDY_STATUS_SUCCESS', '2': 3},
  ],
};

/// Descriptor for `BuddyStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List buddyStatusDescriptor = $convert.base64Decode(
    'CgtCdWRkeVN0YXR1cxIcChhCVUREWV9TVEFUVVNfVU5TUEVDSUZJRUQQABIVChFCVUREWV9TVE'
    'FUVVNfTk9ORRABEhcKE0JVRERZX1NUQVRVU19GQUlMRUQQAhIYChRCVUREWV9TVEFUVVNfU1VD'
    'Q0VTUxAD');

@$core.Deprecated('Use getMyMatchmakingStatusRequestDescriptor instead')
const GetMyMatchmakingStatusRequest$json = {
  '1': 'GetMyMatchmakingStatusRequest',
};

/// Descriptor for `GetMyMatchmakingStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMyMatchmakingStatusRequestDescriptor =
    $convert.base64Decode('Ch1HZXRNeU1hdGNobWFraW5nU3RhdHVzUmVxdWVzdA==');

@$core.Deprecated('Use getMyMatchmakingStatusResponseDescriptor instead')
const GetMyMatchmakingStatusResponse$json = {
  '1': 'GetMyMatchmakingStatusResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.public.matchmaking.v1.MatchmakingStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `GetMyMatchmakingStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMyMatchmakingStatusResponseDescriptor =
    $convert.base64Decode(
        'Ch5HZXRNeU1hdGNobWFraW5nU3RhdHVzUmVzcG9uc2USQAoGc3RhdHVzGAEgASgOMigucHVibG'
        'ljLm1hdGNobWFraW5nLnYxLk1hdGNobWFraW5nU3RhdHVzUgZzdGF0dXM=');

@$core.Deprecated('Use subscribeMyMatchmakingStatusRequestDescriptor instead')
const SubscribeMyMatchmakingStatusRequest$json = {
  '1': 'SubscribeMyMatchmakingStatusRequest',
};

/// Descriptor for `SubscribeMyMatchmakingStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List subscribeMyMatchmakingStatusRequestDescriptor =
    $convert
        .base64Decode('CiNTdWJzY3JpYmVNeU1hdGNobWFraW5nU3RhdHVzUmVxdWVzdA==');

@$core.Deprecated('Use subscribeMyMatchmakingStatusResponseDescriptor instead')
const SubscribeMyMatchmakingStatusResponse$json = {
  '1': 'SubscribeMyMatchmakingStatusResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.public.matchmaking.v1.MatchmakingStatus',
      '10': 'status'
    },
    {
      '1': 'buddy_status',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.public.matchmaking.v1.BuddyStatus',
      '10': 'buddyStatus'
    },
    {
      '1': 'buddy',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.public.matchmaking.v1.Buddy',
      '9': 0,
      '10': 'buddy',
      '17': true
    },
  ],
  '8': [
    {'1': '_buddy'},
  ],
};

/// Descriptor for `SubscribeMyMatchmakingStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List subscribeMyMatchmakingStatusResponseDescriptor =
    $convert.base64Decode(
        'CiRTdWJzY3JpYmVNeU1hdGNobWFraW5nU3RhdHVzUmVzcG9uc2USQAoGc3RhdHVzGAEgASgOMi'
        'gucHVibGljLm1hdGNobWFraW5nLnYxLk1hdGNobWFraW5nU3RhdHVzUgZzdGF0dXMSRQoMYnVk'
        'ZHlfc3RhdHVzGAIgASgOMiIucHVibGljLm1hdGNobWFraW5nLnYxLkJ1ZGR5U3RhdHVzUgtidW'
        'RkeVN0YXR1cxI3CgVidWRkeRgDIAEoCzIcLnB1YmxpYy5tYXRjaG1ha2luZy52MS5CdWRkeUgA'
        'UgVidWRkeYgBAUIICgZfYnVkZHk=');

@$core.Deprecated('Use startMatchmakingRequestDescriptor instead')
const StartMatchmakingRequest$json = {
  '1': 'StartMatchmakingRequest',
};

/// Descriptor for `StartMatchmakingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startMatchmakingRequestDescriptor =
    $convert.base64Decode('ChdTdGFydE1hdGNobWFraW5nUmVxdWVzdA==');

@$core.Deprecated('Use startMatchmakingV2RequestDescriptor instead')
const StartMatchmakingV2Request$json = {
  '1': 'StartMatchmakingV2Request',
  '2': [
    {'1': 'latitude', '3': 1, '4': 1, '5': 1, '10': 'latitude'},
    {'1': 'longitude', '3': 2, '4': 1, '5': 1, '10': 'longitude'},
  ],
};

/// Descriptor for `StartMatchmakingV2Request`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startMatchmakingV2RequestDescriptor =
    $convert.base64Decode(
        'ChlTdGFydE1hdGNobWFraW5nVjJSZXF1ZXN0EhoKCGxhdGl0dWRlGAEgASgBUghsYXRpdHVkZR'
        'IcCglsb25naXR1ZGUYAiABKAFSCWxvbmdpdHVkZQ==');

@$core.Deprecated('Use startMatchmakingResponseDescriptor instead')
const StartMatchmakingResponse$json = {
  '1': 'StartMatchmakingResponse',
  '2': [
    {'1': 'party_id', '3': 1, '4': 1, '5': 9, '10': 'partyId'},
  ],
};

/// Descriptor for `StartMatchmakingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startMatchmakingResponseDescriptor =
    $convert.base64Decode(
        'ChhTdGFydE1hdGNobWFraW5nUmVzcG9uc2USGQoIcGFydHlfaWQYASABKAlSB3BhcnR5SWQ=');

@$core.Deprecated('Use cancelMatchmakingRequestDescriptor instead')
const CancelMatchmakingRequest$json = {
  '1': 'CancelMatchmakingRequest',
};

/// Descriptor for `CancelMatchmakingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelMatchmakingRequestDescriptor =
    $convert.base64Decode('ChhDYW5jZWxNYXRjaG1ha2luZ1JlcXVlc3Q=');

@$core.Deprecated('Use cancelMatchmakingResponseDescriptor instead')
const CancelMatchmakingResponse$json = {
  '1': 'CancelMatchmakingResponse',
};

/// Descriptor for `CancelMatchmakingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelMatchmakingResponseDescriptor =
    $convert.base64Decode('ChlDYW5jZWxNYXRjaG1ha2luZ1Jlc3BvbnNl');

@$core.Deprecated('Use subscribeWaitingUserCountRequestDescriptor instead')
const SubscribeWaitingUserCountRequest$json = {
  '1': 'SubscribeWaitingUserCountRequest',
  '2': [
    {'1': 'latitude', '3': 1, '4': 1, '5': 1, '10': 'latitude'},
    {'1': 'longitude', '3': 2, '4': 1, '5': 1, '10': 'longitude'},
  ],
};

/// Descriptor for `SubscribeWaitingUserCountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List subscribeWaitingUserCountRequestDescriptor =
    $convert.base64Decode(
        'CiBTdWJzY3JpYmVXYWl0aW5nVXNlckNvdW50UmVxdWVzdBIaCghsYXRpdHVkZRgBIAEoAVIIbG'
        'F0aXR1ZGUSHAoJbG9uZ2l0dWRlGAIgASgBUglsb25naXR1ZGU=');

@$core.Deprecated('Use subscribeWaitingUserCountResponseDescriptor instead')
const SubscribeWaitingUserCountResponse$json = {
  '1': 'SubscribeWaitingUserCountResponse',
  '2': [
    {
      '1': 'waiting_user_count',
      '3': 1,
      '4': 1,
      '5': 13,
      '10': 'waitingUserCount'
    },
    {
      '1': 'counted_at',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'countedAt'
    },
  ],
};

/// Descriptor for `SubscribeWaitingUserCountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List subscribeWaitingUserCountResponseDescriptor =
    $convert.base64Decode(
        'CiFTdWJzY3JpYmVXYWl0aW5nVXNlckNvdW50UmVzcG9uc2USLAoSd2FpdGluZ191c2VyX2NvdW'
        '50GAEgASgNUhB3YWl0aW5nVXNlckNvdW50EjkKCmNvdW50ZWRfYXQYAiABKAsyGi5nb29nbGUu'
        'cHJvdG9idWYuVGltZXN0YW1wUgljb3VudGVkQXQ=');

@$core.Deprecated('Use buddyDescriptor instead')
const Buddy$json = {
  '1': 'Buddy',
  '2': [
    {'1': 'buddy_id', '3': 1, '4': 1, '5': 9, '10': 'buddyId'},
    {'1': 'buddy_user_id', '3': 2, '4': 1, '5': 9, '10': 'buddyUserId'},
  ],
};

/// Descriptor for `Buddy`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List buddyDescriptor = $convert.base64Decode(
    'CgVCdWRkeRIZCghidWRkeV9pZBgBIAEoCVIHYnVkZHlJZBIiCg1idWRkeV91c2VyX2lkGAIgAS'
    'gJUgtidWRkeVVzZXJJZA==');

@$core.Deprecated('Use createMyInviteCodeRequestDescriptor instead')
const CreateMyInviteCodeRequest$json = {
  '1': 'CreateMyInviteCodeRequest',
  '2': [
    {'1': 'latitude', '3': 1, '4': 1, '5': 1, '10': 'latitude'},
    {'1': 'longitude', '3': 2, '4': 1, '5': 1, '10': 'longitude'},
  ],
};

/// Descriptor for `CreateMyInviteCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createMyInviteCodeRequestDescriptor =
    $convert.base64Decode(
        'ChlDcmVhdGVNeUludml0ZUNvZGVSZXF1ZXN0EhoKCGxhdGl0dWRlGAEgASgBUghsYXRpdHVkZR'
        'IcCglsb25naXR1ZGUYAiABKAFSCWxvbmdpdHVkZQ==');

@$core.Deprecated('Use createMyInviteCodeResponseDescriptor instead')
const CreateMyInviteCodeResponse$json = {
  '1': 'CreateMyInviteCodeResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {
      '1': 'expires_at',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expiresAt'
    },
  ],
};

/// Descriptor for `CreateMyInviteCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createMyInviteCodeResponseDescriptor =
    $convert.base64Decode(
        'ChpDcmVhdGVNeUludml0ZUNvZGVSZXNwb25zZRISCgRjb2RlGAEgASgJUgRjb2RlEjkKCmV4cG'
        'lyZXNfYXQYAiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUglleHBpcmVzQXQ=');

@$core.Deprecated('Use createBuddyByInviteCodeRequestDescriptor instead')
const CreateBuddyByInviteCodeRequest$json = {
  '1': 'CreateBuddyByInviteCodeRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'latitude', '3': 2, '4': 1, '5': 1, '10': 'latitude'},
    {'1': 'longitude', '3': 3, '4': 1, '5': 1, '10': 'longitude'},
  ],
};

/// Descriptor for `CreateBuddyByInviteCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createBuddyByInviteCodeRequestDescriptor =
    $convert.base64Decode(
        'Ch5DcmVhdGVCdWRkeUJ5SW52aXRlQ29kZVJlcXVlc3QSEgoEY29kZRgBIAEoCVIEY29kZRIaCg'
        'hsYXRpdHVkZRgCIAEoAVIIbGF0aXR1ZGUSHAoJbG9uZ2l0dWRlGAMgASgBUglsb25naXR1ZGU=');

@$core.Deprecated('Use createBuddyByInviteCodeResponseDescriptor instead')
const CreateBuddyByInviteCodeResponse$json = {
  '1': 'CreateBuddyByInviteCodeResponse',
  '2': [
    {
      '1': 'buddy',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.matchmaking.v1.Buddy',
      '10': 'buddy'
    },
  ],
};

/// Descriptor for `CreateBuddyByInviteCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createBuddyByInviteCodeResponseDescriptor =
    $convert.base64Decode(
        'Ch9DcmVhdGVCdWRkeUJ5SW52aXRlQ29kZVJlc3BvbnNlEjIKBWJ1ZGR5GAEgASgLMhwucHVibG'
        'ljLm1hdGNobWFraW5nLnYxLkJ1ZGR5UgVidWRkeQ==');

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

const $core.Map<$core.String, $core.dynamic> MatchmakingServiceBase$json = {
  '1': 'MatchmakingService',
  '2': [
    {
      '1': 'GetMyMatchmakingStatus',
      '2': '.public.matchmaking.v1.GetMyMatchmakingStatusRequest',
      '3': '.public.matchmaking.v1.GetMyMatchmakingStatusResponse'
    },
    {
      '1': 'StartMatchmaking',
      '2': '.public.matchmaking.v1.StartMatchmakingRequest',
      '3': '.public.matchmaking.v1.StartMatchmakingResponse',
      '6': true
    },
    {
      '1': 'StartMatchmakingV2',
      '2': '.public.matchmaking.v1.StartMatchmakingV2Request',
      '3': '.public.matchmaking.v1.StartMatchmakingResponse',
      '6': true
    },
    {
      '1': 'CancelMatchmaking',
      '2': '.public.matchmaking.v1.CancelMatchmakingRequest',
      '3': '.public.matchmaking.v1.CancelMatchmakingResponse'
    },
    {
      '1': 'SubscribeMyMatchmakingStatus',
      '2': '.public.matchmaking.v1.SubscribeMyMatchmakingStatusRequest',
      '3': '.public.matchmaking.v1.SubscribeMyMatchmakingStatusResponse',
      '6': true
    },
    {
      '1': 'SubscribeWaitingUserCount',
      '2': '.public.matchmaking.v1.SubscribeWaitingUserCountRequest',
      '3': '.public.matchmaking.v1.SubscribeWaitingUserCountResponse',
      '6': true
    },
    {
      '1': 'CreateMyInviteCode',
      '2': '.public.matchmaking.v1.CreateMyInviteCodeRequest',
      '3': '.public.matchmaking.v1.CreateMyInviteCodeResponse'
    },
    {
      '1': 'CreateBuddyByInviteCode',
      '2': '.public.matchmaking.v1.CreateBuddyByInviteCodeRequest',
      '3': '.public.matchmaking.v1.CreateBuddyByInviteCodeResponse'
    },
    {
      '1': 'DeleteMyBuddy',
      '2': '.public.matchmaking.v1.DeleteMyBuddyRequest',
      '3': '.public.matchmaking.v1.DeleteMyBuddyResponse'
    },
  ],
};

@$core.Deprecated('Use matchmakingServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    MatchmakingServiceBase$messageJson = {
  '.public.matchmaking.v1.GetMyMatchmakingStatusRequest':
      GetMyMatchmakingStatusRequest$json,
  '.public.matchmaking.v1.GetMyMatchmakingStatusResponse':
      GetMyMatchmakingStatusResponse$json,
  '.public.matchmaking.v1.StartMatchmakingRequest':
      StartMatchmakingRequest$json,
  '.public.matchmaking.v1.StartMatchmakingResponse':
      StartMatchmakingResponse$json,
  '.public.matchmaking.v1.StartMatchmakingV2Request':
      StartMatchmakingV2Request$json,
  '.public.matchmaking.v1.CancelMatchmakingRequest':
      CancelMatchmakingRequest$json,
  '.public.matchmaking.v1.CancelMatchmakingResponse':
      CancelMatchmakingResponse$json,
  '.public.matchmaking.v1.SubscribeMyMatchmakingStatusRequest':
      SubscribeMyMatchmakingStatusRequest$json,
  '.public.matchmaking.v1.SubscribeMyMatchmakingStatusResponse':
      SubscribeMyMatchmakingStatusResponse$json,
  '.public.matchmaking.v1.Buddy': Buddy$json,
  '.public.matchmaking.v1.SubscribeWaitingUserCountRequest':
      SubscribeWaitingUserCountRequest$json,
  '.public.matchmaking.v1.SubscribeWaitingUserCountResponse':
      SubscribeWaitingUserCountResponse$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.public.matchmaking.v1.CreateMyInviteCodeRequest':
      CreateMyInviteCodeRequest$json,
  '.public.matchmaking.v1.CreateMyInviteCodeResponse':
      CreateMyInviteCodeResponse$json,
  '.public.matchmaking.v1.CreateBuddyByInviteCodeRequest':
      CreateBuddyByInviteCodeRequest$json,
  '.public.matchmaking.v1.CreateBuddyByInviteCodeResponse':
      CreateBuddyByInviteCodeResponse$json,
  '.public.matchmaking.v1.DeleteMyBuddyRequest': DeleteMyBuddyRequest$json,
  '.public.matchmaking.v1.DeleteMyBuddyResponse': DeleteMyBuddyResponse$json,
};

/// Descriptor for `MatchmakingService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List matchmakingServiceDescriptor = $convert.base64Decode(
    'ChJNYXRjaG1ha2luZ1NlcnZpY2UShQEKFkdldE15TWF0Y2htYWtpbmdTdGF0dXMSNC5wdWJsaW'
    'MubWF0Y2htYWtpbmcudjEuR2V0TXlNYXRjaG1ha2luZ1N0YXR1c1JlcXVlc3QaNS5wdWJsaWMu'
    'bWF0Y2htYWtpbmcudjEuR2V0TXlNYXRjaG1ha2luZ1N0YXR1c1Jlc3BvbnNlEnUKEFN0YXJ0TW'
    'F0Y2htYWtpbmcSLi5wdWJsaWMubWF0Y2htYWtpbmcudjEuU3RhcnRNYXRjaG1ha2luZ1JlcXVl'
    'c3QaLy5wdWJsaWMubWF0Y2htYWtpbmcudjEuU3RhcnRNYXRjaG1ha2luZ1Jlc3BvbnNlMAESeQ'
    'oSU3RhcnRNYXRjaG1ha2luZ1YyEjAucHVibGljLm1hdGNobWFraW5nLnYxLlN0YXJ0TWF0Y2ht'
    'YWtpbmdWMlJlcXVlc3QaLy5wdWJsaWMubWF0Y2htYWtpbmcudjEuU3RhcnRNYXRjaG1ha2luZ1'
    'Jlc3BvbnNlMAESdgoRQ2FuY2VsTWF0Y2htYWtpbmcSLy5wdWJsaWMubWF0Y2htYWtpbmcudjEu'
    'Q2FuY2VsTWF0Y2htYWtpbmdSZXF1ZXN0GjAucHVibGljLm1hdGNobWFraW5nLnYxLkNhbmNlbE'
    '1hdGNobWFraW5nUmVzcG9uc2USmQEKHFN1YnNjcmliZU15TWF0Y2htYWtpbmdTdGF0dXMSOi5w'
    'dWJsaWMubWF0Y2htYWtpbmcudjEuU3Vic2NyaWJlTXlNYXRjaG1ha2luZ1N0YXR1c1JlcXVlc3'
    'QaOy5wdWJsaWMubWF0Y2htYWtpbmcudjEuU3Vic2NyaWJlTXlNYXRjaG1ha2luZ1N0YXR1c1Jl'
    'c3BvbnNlMAESkAEKGVN1YnNjcmliZVdhaXRpbmdVc2VyQ291bnQSNy5wdWJsaWMubWF0Y2htYW'
    'tpbmcudjEuU3Vic2NyaWJlV2FpdGluZ1VzZXJDb3VudFJlcXVlc3QaOC5wdWJsaWMubWF0Y2ht'
    'YWtpbmcudjEuU3Vic2NyaWJlV2FpdGluZ1VzZXJDb3VudFJlc3BvbnNlMAESeQoSQ3JlYXRlTX'
    'lJbnZpdGVDb2RlEjAucHVibGljLm1hdGNobWFraW5nLnYxLkNyZWF0ZU15SW52aXRlQ29kZVJl'
    'cXVlc3QaMS5wdWJsaWMubWF0Y2htYWtpbmcudjEuQ3JlYXRlTXlJbnZpdGVDb2RlUmVzcG9uc2'
    'USiAEKF0NyZWF0ZUJ1ZGR5QnlJbnZpdGVDb2RlEjUucHVibGljLm1hdGNobWFraW5nLnYxLkNy'
    'ZWF0ZUJ1ZGR5QnlJbnZpdGVDb2RlUmVxdWVzdBo2LnB1YmxpYy5tYXRjaG1ha2luZy52MS5Dcm'
    'VhdGVCdWRkeUJ5SW52aXRlQ29kZVJlc3BvbnNlEmoKDURlbGV0ZU15QnVkZHkSKy5wdWJsaWMu'
    'bWF0Y2htYWtpbmcudjEuRGVsZXRlTXlCdWRkeVJlcXVlc3QaLC5wdWJsaWMubWF0Y2htYWtpbm'
    'cudjEuRGVsZXRlTXlCdWRkeVJlc3BvbnNl');
