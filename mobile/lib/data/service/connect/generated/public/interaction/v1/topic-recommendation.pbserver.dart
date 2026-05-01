// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/topic-recommendation.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'topic-recommendation.pb.dart' as $0;
import 'topic-recommendation.pbjson.dart';

export 'topic-recommendation.pb.dart';

abstract class TopicRecommendationServiceBase extends $pb.GeneratedService {
  $async.Future<$0.RequestTopicRecommendationResponse>
      requestTopicRecommendation(
          $pb.ServerContext ctx, $0.RequestTopicRecommendationRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'RequestTopicRecommendation':
        return $0.RequestTopicRecommendationRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'RequestTopicRecommendation':
        return requestTopicRecommendation(
            ctx, request as $0.RequestTopicRecommendationRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      TopicRecommendationServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => TopicRecommendationServiceBase$messageJson;
}
