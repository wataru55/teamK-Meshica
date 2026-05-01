// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/topic-recommendation.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class RequestTopicRecommendationStatus extends $pb.ProtobufEnum {
  static const RequestTopicRecommendationStatus
      REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED =
      RequestTopicRecommendationStatus._(
          0,
          _omitEnumNames
              ? ''
              : 'REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED');
  static const RequestTopicRecommendationStatus
      REQUEST_TOPIC_RECOMMENDATION_STATUS_IN_PROGRESS =
      RequestTopicRecommendationStatus._(
          1,
          _omitEnumNames
              ? ''
              : 'REQUEST_TOPIC_RECOMMENDATION_STATUS_IN_PROGRESS');
  static const RequestTopicRecommendationStatus
      REQUEST_TOPIC_RECOMMENDATION_STATUS_SUCCEEDED =
      RequestTopicRecommendationStatus._(
          2,
          _omitEnumNames
              ? ''
              : 'REQUEST_TOPIC_RECOMMENDATION_STATUS_SUCCEEDED');
  static const RequestTopicRecommendationStatus
      REQUEST_TOPIC_RECOMMENDATION_STATUS_FAILED =
      RequestTopicRecommendationStatus._(3,
          _omitEnumNames ? '' : 'REQUEST_TOPIC_RECOMMENDATION_STATUS_FAILED');
  static const RequestTopicRecommendationStatus
      REQUEST_TOPIC_RECOMMENDATION_STATUS_RATE_LIMITED =
      RequestTopicRecommendationStatus._(
          4,
          _omitEnumNames
              ? ''
              : 'REQUEST_TOPIC_RECOMMENDATION_STATUS_RATE_LIMITED');
  static const RequestTopicRecommendationStatus
      REQUEST_TOPIC_RECOMMENDATION_STATUS_NO_TOPIC_FOUND =
      RequestTopicRecommendationStatus._(
          5,
          _omitEnumNames
              ? ''
              : 'REQUEST_TOPIC_RECOMMENDATION_STATUS_NO_TOPIC_FOUND');

  static const $core.List<RequestTopicRecommendationStatus> values =
      <RequestTopicRecommendationStatus>[
    REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED,
    REQUEST_TOPIC_RECOMMENDATION_STATUS_IN_PROGRESS,
    REQUEST_TOPIC_RECOMMENDATION_STATUS_SUCCEEDED,
    REQUEST_TOPIC_RECOMMENDATION_STATUS_FAILED,
    REQUEST_TOPIC_RECOMMENDATION_STATUS_RATE_LIMITED,
    REQUEST_TOPIC_RECOMMENDATION_STATUS_NO_TOPIC_FOUND,
  ];

  static final $core.List<RequestTopicRecommendationStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static RequestTopicRecommendationStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const RequestTopicRecommendationStatus._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
