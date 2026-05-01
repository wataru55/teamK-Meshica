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

import 'topic-recommendation.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'topic-recommendation.pbenum.dart';

class RequestTopicRecommendationRequest extends $pb.GeneratedMessage {
  factory RequestTopicRecommendationRequest({
    $core.String? partyId,
  }) {
    final result = create();
    if (partyId != null) result.partyId = partyId;
    return result;
  }

  RequestTopicRecommendationRequest._();

  factory RequestTopicRecommendationRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RequestTopicRecommendationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestTopicRecommendationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'partyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestTopicRecommendationRequest clone() =>
      RequestTopicRecommendationRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestTopicRecommendationRequest copyWith(
          void Function(RequestTopicRecommendationRequest) updates) =>
      super.copyWith((message) =>
              updates(message as RequestTopicRecommendationRequest))
          as RequestTopicRecommendationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RequestTopicRecommendationRequest create() =>
      RequestTopicRecommendationRequest._();
  @$core.override
  RequestTopicRecommendationRequest createEmptyInstance() => create();
  static $pb.PbList<RequestTopicRecommendationRequest> createRepeated() =>
      $pb.PbList<RequestTopicRecommendationRequest>();
  @$core.pragma('dart2js:noInline')
  static RequestTopicRecommendationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestTopicRecommendationRequest>(
          create);
  static RequestTopicRecommendationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get partyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set partyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPartyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPartyId() => $_clearField(1);
}

class RequestTopicRecommendationResponse extends $pb.GeneratedMessage {
  factory RequestTopicRecommendationResponse({
    RequestTopicRecommendationStatus? status,
  }) {
    final result = create();
    if (status != null) result.status = status;
    return result;
  }

  RequestTopicRecommendationResponse._();

  factory RequestTopicRecommendationResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RequestTopicRecommendationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestTopicRecommendationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..e<RequestTopicRecommendationStatus>(
        1, _omitFieldNames ? '' : 'status', $pb.PbFieldType.OE,
        defaultOrMaker: RequestTopicRecommendationStatus
            .REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED,
        valueOf: RequestTopicRecommendationStatus.valueOf,
        enumValues: RequestTopicRecommendationStatus.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestTopicRecommendationResponse clone() =>
      RequestTopicRecommendationResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestTopicRecommendationResponse copyWith(
          void Function(RequestTopicRecommendationResponse) updates) =>
      super.copyWith((message) =>
              updates(message as RequestTopicRecommendationResponse))
          as RequestTopicRecommendationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RequestTopicRecommendationResponse create() =>
      RequestTopicRecommendationResponse._();
  @$core.override
  RequestTopicRecommendationResponse createEmptyInstance() => create();
  static $pb.PbList<RequestTopicRecommendationResponse> createRepeated() =>
      $pb.PbList<RequestTopicRecommendationResponse>();
  @$core.pragma('dart2js:noInline')
  static RequestTopicRecommendationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestTopicRecommendationResponse>(
          create);
  static RequestTopicRecommendationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  RequestTopicRecommendationStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(RequestTopicRecommendationStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class TopicRecommendationServiceApi {
  final $pb.RpcClient _client;

  TopicRecommendationServiceApi(this._client);

  $async.Future<RequestTopicRecommendationResponse> requestTopicRecommendation(
          $pb.ClientContext? ctx, RequestTopicRecommendationRequest request) =>
      _client.invoke<RequestTopicRecommendationResponse>(
          ctx,
          'TopicRecommendationService',
          'RequestTopicRecommendation',
          request,
          RequestTopicRecommendationResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
