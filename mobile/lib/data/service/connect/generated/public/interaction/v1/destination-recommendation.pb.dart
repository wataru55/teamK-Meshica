// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/destination-recommendation.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'destination-recommendation.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'destination-recommendation.pbenum.dart';

class RequestDestinationRecommendationRequest extends $pb.GeneratedMessage {
  factory RequestDestinationRecommendationRequest({
    $core.String? partyId,
  }) {
    final result = create();
    if (partyId != null) result.partyId = partyId;
    return result;
  }

  RequestDestinationRecommendationRequest._();

  factory RequestDestinationRecommendationRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RequestDestinationRecommendationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestDestinationRecommendationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'partyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestDestinationRecommendationRequest clone() =>
      RequestDestinationRecommendationRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestDestinationRecommendationRequest copyWith(
          void Function(RequestDestinationRecommendationRequest) updates) =>
      super.copyWith((message) =>
              updates(message as RequestDestinationRecommendationRequest))
          as RequestDestinationRecommendationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RequestDestinationRecommendationRequest create() =>
      RequestDestinationRecommendationRequest._();
  @$core.override
  RequestDestinationRecommendationRequest createEmptyInstance() => create();
  static $pb.PbList<RequestDestinationRecommendationRequest> createRepeated() =>
      $pb.PbList<RequestDestinationRecommendationRequest>();
  @$core.pragma('dart2js:noInline')
  static RequestDestinationRecommendationRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
          RequestDestinationRecommendationRequest>(create);
  static RequestDestinationRecommendationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get partyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set partyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPartyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPartyId() => $_clearField(1);
}

class RequestDestinationRecommendationResponse extends $pb.GeneratedMessage {
  factory RequestDestinationRecommendationResponse({
    RequestDestinationRecommendationStatus? status,
  }) {
    final result = create();
    if (status != null) result.status = status;
    return result;
  }

  RequestDestinationRecommendationResponse._();

  factory RequestDestinationRecommendationResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RequestDestinationRecommendationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestDestinationRecommendationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..e<RequestDestinationRecommendationStatus>(
        1, _omitFieldNames ? '' : 'status', $pb.PbFieldType.OE,
        defaultOrMaker: RequestDestinationRecommendationStatus
            .REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED,
        valueOf: RequestDestinationRecommendationStatus.valueOf,
        enumValues: RequestDestinationRecommendationStatus.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestDestinationRecommendationResponse clone() =>
      RequestDestinationRecommendationResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestDestinationRecommendationResponse copyWith(
          void Function(RequestDestinationRecommendationResponse) updates) =>
      super.copyWith((message) =>
              updates(message as RequestDestinationRecommendationResponse))
          as RequestDestinationRecommendationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RequestDestinationRecommendationResponse create() =>
      RequestDestinationRecommendationResponse._();
  @$core.override
  RequestDestinationRecommendationResponse createEmptyInstance() => create();
  static $pb.PbList<RequestDestinationRecommendationResponse>
      createRepeated() =>
          $pb.PbList<RequestDestinationRecommendationResponse>();
  @$core.pragma('dart2js:noInline')
  static RequestDestinationRecommendationResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
          RequestDestinationRecommendationResponse>(create);
  static RequestDestinationRecommendationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  RequestDestinationRecommendationStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(RequestDestinationRecommendationStatus value) =>
      $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class DestinationRecommendationServiceApi {
  final $pb.RpcClient _client;

  DestinationRecommendationServiceApi(this._client);

  $async.Future<RequestDestinationRecommendationResponse>
      requestDestinationRecommendation($pb.ClientContext? ctx,
              RequestDestinationRecommendationRequest request) =>
          _client.invoke<RequestDestinationRecommendationResponse>(
              ctx,
              'DestinationRecommendationService',
              'RequestDestinationRecommendation',
              request,
              RequestDestinationRecommendationResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
