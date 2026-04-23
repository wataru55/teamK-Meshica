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

@$core.Deprecated('Use startMatchmakingRequestDescriptor instead')
const StartMatchmakingRequest$json = {
  '1': 'StartMatchmakingRequest',
};

/// Descriptor for `StartMatchmakingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startMatchmakingRequestDescriptor =
    $convert.base64Decode('ChdTdGFydE1hdGNobWFraW5nUmVxdWVzdA==');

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
};

/// Descriptor for `SubscribeWaitingUserCountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List subscribeWaitingUserCountRequestDescriptor =
    $convert.base64Decode('CiBTdWJzY3JpYmVXYWl0aW5nVXNlckNvdW50UmVxdWVzdA==');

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
      '1': 'CancelMatchmaking',
      '2': '.public.matchmaking.v1.CancelMatchmakingRequest',
      '3': '.public.matchmaking.v1.CancelMatchmakingResponse'
    },
    {
      '1': 'SubscribeWaitingUserCount',
      '2': '.public.matchmaking.v1.SubscribeWaitingUserCountRequest',
      '3': '.public.matchmaking.v1.SubscribeWaitingUserCountResponse',
      '6': true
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
  '.public.matchmaking.v1.CancelMatchmakingRequest':
      CancelMatchmakingRequest$json,
  '.public.matchmaking.v1.CancelMatchmakingResponse':
      CancelMatchmakingResponse$json,
  '.public.matchmaking.v1.SubscribeWaitingUserCountRequest':
      SubscribeWaitingUserCountRequest$json,
  '.public.matchmaking.v1.SubscribeWaitingUserCountResponse':
      SubscribeWaitingUserCountResponse$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
};

/// Descriptor for `MatchmakingService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List matchmakingServiceDescriptor = $convert.base64Decode(
    'ChJNYXRjaG1ha2luZ1NlcnZpY2UShQEKFkdldE15TWF0Y2htYWtpbmdTdGF0dXMSNC5wdWJsaW'
    'MubWF0Y2htYWtpbmcudjEuR2V0TXlNYXRjaG1ha2luZ1N0YXR1c1JlcXVlc3QaNS5wdWJsaWMu'
    'bWF0Y2htYWtpbmcudjEuR2V0TXlNYXRjaG1ha2luZ1N0YXR1c1Jlc3BvbnNlEnUKEFN0YXJ0TW'
    'F0Y2htYWtpbmcSLi5wdWJsaWMubWF0Y2htYWtpbmcudjEuU3RhcnRNYXRjaG1ha2luZ1JlcXVl'
    'c3QaLy5wdWJsaWMubWF0Y2htYWtpbmcudjEuU3RhcnRNYXRjaG1ha2luZ1Jlc3BvbnNlMAESdg'
    'oRQ2FuY2VsTWF0Y2htYWtpbmcSLy5wdWJsaWMubWF0Y2htYWtpbmcudjEuQ2FuY2VsTWF0Y2ht'
    'YWtpbmdSZXF1ZXN0GjAucHVibGljLm1hdGNobWFraW5nLnYxLkNhbmNlbE1hdGNobWFraW5nUm'
    'VzcG9uc2USkAEKGVN1YnNjcmliZVdhaXRpbmdVc2VyQ291bnQSNy5wdWJsaWMubWF0Y2htYWtp'
    'bmcudjEuU3Vic2NyaWJlV2FpdGluZ1VzZXJDb3VudFJlcXVlc3QaOC5wdWJsaWMubWF0Y2htYW'
    'tpbmcudjEuU3Vic2NyaWJlV2FpdGluZ1VzZXJDb3VudFJlc3BvbnNlMAE=');
