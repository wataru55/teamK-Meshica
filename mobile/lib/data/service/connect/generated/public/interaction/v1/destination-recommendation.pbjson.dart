// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/destination-recommendation.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core
    .Deprecated('Use requestDestinationRecommendationStatusDescriptor instead')
const RequestDestinationRecommendationStatus$json = {
  '1': 'RequestDestinationRecommendationStatus',
  '2': [
    {'1': 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS', '2': 1},
    {'1': 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED', '2': 2},
    {'1': 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_FAILED', '2': 3},
    {'1': 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED', '2': 4},
    {
      '1': 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_NO_DESTINATION_FOUND',
      '2': 5
    },
  ],
};

/// Descriptor for `RequestDestinationRecommendationStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List requestDestinationRecommendationStatusDescriptor = $convert.base64Decode(
    'CiZSZXF1ZXN0RGVzdGluYXRpb25SZWNvbW1lbmRhdGlvblN0YXR1cxI5CjVSRVFVRVNUX0RFU1'
    'RJTkFUSU9OX1JFQ09NTUVOREFUSU9OX1NUQVRVU19VTlNQRUNJRklFRBAAEjkKNVJFUVVFU1Rf'
    'REVTVElOQVRJT05fUkVDT01NRU5EQVRJT05fU1RBVFVTX0lOX1BST0dSRVNTEAESNwozUkVRVU'
    'VTVF9ERVNUSU5BVElPTl9SRUNPTU1FTkRBVElPTl9TVEFUVVNfU1VDQ0VFREVEEAISNAowUkVR'
    'VUVTVF9ERVNUSU5BVElPTl9SRUNPTU1FTkRBVElPTl9TVEFUVVNfRkFJTEVEEAMSOgo2UkVRVU'
    'VTVF9ERVNUSU5BVElPTl9SRUNPTU1FTkRBVElPTl9TVEFUVVNfUkFURV9MSU1JVEVEEAQSQgo+'
    'UkVRVUVTVF9ERVNUSU5BVElPTl9SRUNPTU1FTkRBVElPTl9TVEFUVVNfTk9fREVTVElOQVRJT0'
    '5fRk9VTkQQBQ==');

@$core
    .Deprecated('Use requestDestinationRecommendationRequestDescriptor instead')
const RequestDestinationRecommendationRequest$json = {
  '1': 'RequestDestinationRecommendationRequest',
  '2': [
    {'1': 'party_id', '3': 1, '4': 1, '5': 9, '10': 'partyId'},
  ],
};

/// Descriptor for `RequestDestinationRecommendationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestDestinationRecommendationRequestDescriptor =
    $convert.base64Decode(
        'CidSZXF1ZXN0RGVzdGluYXRpb25SZWNvbW1lbmRhdGlvblJlcXVlc3QSGQoIcGFydHlfaWQYAS'
        'ABKAlSB3BhcnR5SWQ=');

@$core.Deprecated(
    'Use requestDestinationRecommendationResponseDescriptor instead')
const RequestDestinationRecommendationResponse$json = {
  '1': 'RequestDestinationRecommendationResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.public.interaction.v1.RequestDestinationRecommendationStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `RequestDestinationRecommendationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestDestinationRecommendationResponseDescriptor =
    $convert.base64Decode(
        'CihSZXF1ZXN0RGVzdGluYXRpb25SZWNvbW1lbmRhdGlvblJlc3BvbnNlElUKBnN0YXR1cxgBIA'
        'EoDjI9LnB1YmxpYy5pbnRlcmFjdGlvbi52MS5SZXF1ZXN0RGVzdGluYXRpb25SZWNvbW1lbmRh'
        'dGlvblN0YXR1c1IGc3RhdHVz');

const $core.Map<$core.String, $core.dynamic>
    DestinationRecommendationServiceBase$json = {
  '1': 'DestinationRecommendationService',
  '2': [
    {
      '1': 'RequestDestinationRecommendation',
      '2': '.public.interaction.v1.RequestDestinationRecommendationRequest',
      '3': '.public.interaction.v1.RequestDestinationRecommendationResponse',
      '6': true
    },
  ],
};

@$core.Deprecated('Use destinationRecommendationServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    DestinationRecommendationServiceBase$messageJson = {
  '.public.interaction.v1.RequestDestinationRecommendationRequest':
      RequestDestinationRecommendationRequest$json,
  '.public.interaction.v1.RequestDestinationRecommendationResponse':
      RequestDestinationRecommendationResponse$json,
};

/// Descriptor for `DestinationRecommendationService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List destinationRecommendationServiceDescriptor =
    $convert.base64Decode(
        'CiBEZXN0aW5hdGlvblJlY29tbWVuZGF0aW9uU2VydmljZRKlAQogUmVxdWVzdERlc3RpbmF0aW'
        '9uUmVjb21tZW5kYXRpb24SPi5wdWJsaWMuaW50ZXJhY3Rpb24udjEuUmVxdWVzdERlc3RpbmF0'
        'aW9uUmVjb21tZW5kYXRpb25SZXF1ZXN0Gj8ucHVibGljLmludGVyYWN0aW9uLnYxLlJlcXVlc3'
        'REZXN0aW5hdGlvblJlY29tbWVuZGF0aW9uUmVzcG9uc2UwAQ==');
