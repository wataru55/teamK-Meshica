// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/destination-recommendation.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class RequestDestinationRecommendationStatus extends $pb.ProtobufEnum {
  static const RequestDestinationRecommendationStatus
      REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED =
      RequestDestinationRecommendationStatus._(
          0,
          _omitEnumNames
              ? ''
              : 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED');
  static const RequestDestinationRecommendationStatus
      REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS =
      RequestDestinationRecommendationStatus._(
          1,
          _omitEnumNames
              ? ''
              : 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS');
  static const RequestDestinationRecommendationStatus
      REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED =
      RequestDestinationRecommendationStatus._(
          2,
          _omitEnumNames
              ? ''
              : 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED');
  static const RequestDestinationRecommendationStatus
      REQUEST_DESTINATION_RECOMMENDATION_STATUS_FAILED =
      RequestDestinationRecommendationStatus._(
          3,
          _omitEnumNames
              ? ''
              : 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_FAILED');
  static const RequestDestinationRecommendationStatus
      REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED =
      RequestDestinationRecommendationStatus._(
          4,
          _omitEnumNames
              ? ''
              : 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED');
  static const RequestDestinationRecommendationStatus
      REQUEST_DESTINATION_RECOMMENDATION_STATUS_NO_DESTINATION_FOUND =
      RequestDestinationRecommendationStatus._(
          5,
          _omitEnumNames
              ? ''
              : 'REQUEST_DESTINATION_RECOMMENDATION_STATUS_NO_DESTINATION_FOUND');

  static const $core.List<RequestDestinationRecommendationStatus> values =
      <RequestDestinationRecommendationStatus>[
    REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED,
    REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS,
    REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED,
    REQUEST_DESTINATION_RECOMMENDATION_STATUS_FAILED,
    REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED,
    REQUEST_DESTINATION_RECOMMENDATION_STATUS_NO_DESTINATION_FOUND,
  ];

  static final $core.List<RequestDestinationRecommendationStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static RequestDestinationRecommendationStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const RequestDestinationRecommendationStatus._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
