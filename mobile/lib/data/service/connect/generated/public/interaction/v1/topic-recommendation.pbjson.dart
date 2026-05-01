// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/topic-recommendation.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use requestTopicRecommendationStatusDescriptor instead')
const RequestTopicRecommendationStatus$json = {
  '1': 'RequestTopicRecommendationStatus',
  '2': [
    {'1': 'REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'REQUEST_TOPIC_RECOMMENDATION_STATUS_IN_PROGRESS', '2': 1},
    {'1': 'REQUEST_TOPIC_RECOMMENDATION_STATUS_SUCCEEDED', '2': 2},
    {'1': 'REQUEST_TOPIC_RECOMMENDATION_STATUS_FAILED', '2': 3},
    {'1': 'REQUEST_TOPIC_RECOMMENDATION_STATUS_RATE_LIMITED', '2': 4},
    {'1': 'REQUEST_TOPIC_RECOMMENDATION_STATUS_NO_TOPIC_FOUND', '2': 5},
  ],
};

/// Descriptor for `RequestTopicRecommendationStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List requestTopicRecommendationStatusDescriptor = $convert.base64Decode(
    'CiBSZXF1ZXN0VG9waWNSZWNvbW1lbmRhdGlvblN0YXR1cxIzCi9SRVFVRVNUX1RPUElDX1JFQ0'
    '9NTUVOREFUSU9OX1NUQVRVU19VTlNQRUNJRklFRBAAEjMKL1JFUVVFU1RfVE9QSUNfUkVDT01N'
    'RU5EQVRJT05fU1RBVFVTX0lOX1BST0dSRVNTEAESMQotUkVRVUVTVF9UT1BJQ19SRUNPTU1FTk'
    'RBVElPTl9TVEFUVVNfU1VDQ0VFREVEEAISLgoqUkVRVUVTVF9UT1BJQ19SRUNPTU1FTkRBVElP'
    'Tl9TVEFUVVNfRkFJTEVEEAMSNAowUkVRVUVTVF9UT1BJQ19SRUNPTU1FTkRBVElPTl9TVEFUVV'
    'NfUkFURV9MSU1JVEVEEAQSNgoyUkVRVUVTVF9UT1BJQ19SRUNPTU1FTkRBVElPTl9TVEFUVVNf'
    'Tk9fVE9QSUNfRk9VTkQQBQ==');

@$core.Deprecated('Use requestTopicRecommendationRequestDescriptor instead')
const RequestTopicRecommendationRequest$json = {
  '1': 'RequestTopicRecommendationRequest',
  '2': [
    {'1': 'party_id', '3': 1, '4': 1, '5': 9, '10': 'partyId'},
  ],
};

/// Descriptor for `RequestTopicRecommendationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestTopicRecommendationRequestDescriptor =
    $convert.base64Decode(
        'CiFSZXF1ZXN0VG9waWNSZWNvbW1lbmRhdGlvblJlcXVlc3QSGQoIcGFydHlfaWQYASABKAlSB3'
        'BhcnR5SWQ=');

@$core.Deprecated('Use requestTopicRecommendationResponseDescriptor instead')
const RequestTopicRecommendationResponse$json = {
  '1': 'RequestTopicRecommendationResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.public.interaction.v1.RequestTopicRecommendationStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `RequestTopicRecommendationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestTopicRecommendationResponseDescriptor =
    $convert.base64Decode(
        'CiJSZXF1ZXN0VG9waWNSZWNvbW1lbmRhdGlvblJlc3BvbnNlEk8KBnN0YXR1cxgBIAEoDjI3Ln'
        'B1YmxpYy5pbnRlcmFjdGlvbi52MS5SZXF1ZXN0VG9waWNSZWNvbW1lbmRhdGlvblN0YXR1c1IG'
        'c3RhdHVz');

const $core.Map<$core.String, $core.dynamic>
    TopicRecommendationServiceBase$json = {
  '1': 'TopicRecommendationService',
  '2': [
    {
      '1': 'RequestTopicRecommendation',
      '2': '.public.interaction.v1.RequestTopicRecommendationRequest',
      '3': '.public.interaction.v1.RequestTopicRecommendationResponse',
      '6': true
    },
  ],
};

@$core.Deprecated('Use topicRecommendationServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    TopicRecommendationServiceBase$messageJson = {
  '.public.interaction.v1.RequestTopicRecommendationRequest':
      RequestTopicRecommendationRequest$json,
  '.public.interaction.v1.RequestTopicRecommendationResponse':
      RequestTopicRecommendationResponse$json,
};

/// Descriptor for `TopicRecommendationService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List topicRecommendationServiceDescriptor = $convert.base64Decode(
    'ChpUb3BpY1JlY29tbWVuZGF0aW9uU2VydmljZRKTAQoaUmVxdWVzdFRvcGljUmVjb21tZW5kYX'
    'Rpb24SOC5wdWJsaWMuaW50ZXJhY3Rpb24udjEuUmVxdWVzdFRvcGljUmVjb21tZW5kYXRpb25S'
    'ZXF1ZXN0GjkucHVibGljLmludGVyYWN0aW9uLnYxLlJlcXVlc3RUb3BpY1JlY29tbWVuZGF0aW'
    '9uUmVzcG9uc2UwAQ==');
