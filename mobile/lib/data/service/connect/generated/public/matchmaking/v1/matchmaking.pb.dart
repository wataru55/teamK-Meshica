// This is a generated file - do not edit.
//
// Generated from public/matchmaking/v1/matchmaking.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import '../../../google/protobuf/timestamp.pb.dart' as $0;
import 'matchmaking.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'matchmaking.pbenum.dart';

class GetMyMatchmakingStatusRequest extends $pb.GeneratedMessage {
  factory GetMyMatchmakingStatusRequest() => create();

  GetMyMatchmakingStatusRequest._();

  factory GetMyMatchmakingStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMyMatchmakingStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMyMatchmakingStatusRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyMatchmakingStatusRequest clone() =>
      GetMyMatchmakingStatusRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyMatchmakingStatusRequest copyWith(
          void Function(GetMyMatchmakingStatusRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetMyMatchmakingStatusRequest))
          as GetMyMatchmakingStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMyMatchmakingStatusRequest create() =>
      GetMyMatchmakingStatusRequest._();
  @$core.override
  GetMyMatchmakingStatusRequest createEmptyInstance() => create();
  static $pb.PbList<GetMyMatchmakingStatusRequest> createRepeated() =>
      $pb.PbList<GetMyMatchmakingStatusRequest>();
  @$core.pragma('dart2js:noInline')
  static GetMyMatchmakingStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMyMatchmakingStatusRequest>(create);
  static GetMyMatchmakingStatusRequest? _defaultInstance;
}

class GetMyMatchmakingStatusResponse extends $pb.GeneratedMessage {
  factory GetMyMatchmakingStatusResponse({
    MatchmakingStatus? status,
  }) {
    final result = create();
    if (status != null) result.status = status;
    return result;
  }

  GetMyMatchmakingStatusResponse._();

  factory GetMyMatchmakingStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMyMatchmakingStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMyMatchmakingStatusResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..e<MatchmakingStatus>(
        1, _omitFieldNames ? '' : 'status', $pb.PbFieldType.OE,
        defaultOrMaker: MatchmakingStatus.MATCHMAKING_STATUS_UNSPECIFIED,
        valueOf: MatchmakingStatus.valueOf,
        enumValues: MatchmakingStatus.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyMatchmakingStatusResponse clone() =>
      GetMyMatchmakingStatusResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyMatchmakingStatusResponse copyWith(
          void Function(GetMyMatchmakingStatusResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetMyMatchmakingStatusResponse))
          as GetMyMatchmakingStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMyMatchmakingStatusResponse create() =>
      GetMyMatchmakingStatusResponse._();
  @$core.override
  GetMyMatchmakingStatusResponse createEmptyInstance() => create();
  static $pb.PbList<GetMyMatchmakingStatusResponse> createRepeated() =>
      $pb.PbList<GetMyMatchmakingStatusResponse>();
  @$core.pragma('dart2js:noInline')
  static GetMyMatchmakingStatusResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMyMatchmakingStatusResponse>(create);
  static GetMyMatchmakingStatusResponse? _defaultInstance;

  @$pb.TagNumber(1)
  MatchmakingStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(MatchmakingStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class SubscribeMyMatchmakingStatusRequest extends $pb.GeneratedMessage {
  factory SubscribeMyMatchmakingStatusRequest() => create();

  SubscribeMyMatchmakingStatusRequest._();

  factory SubscribeMyMatchmakingStatusRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SubscribeMyMatchmakingStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubscribeMyMatchmakingStatusRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeMyMatchmakingStatusRequest clone() =>
      SubscribeMyMatchmakingStatusRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeMyMatchmakingStatusRequest copyWith(
          void Function(SubscribeMyMatchmakingStatusRequest) updates) =>
      super.copyWith((message) =>
              updates(message as SubscribeMyMatchmakingStatusRequest))
          as SubscribeMyMatchmakingStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SubscribeMyMatchmakingStatusRequest create() =>
      SubscribeMyMatchmakingStatusRequest._();
  @$core.override
  SubscribeMyMatchmakingStatusRequest createEmptyInstance() => create();
  static $pb.PbList<SubscribeMyMatchmakingStatusRequest> createRepeated() =>
      $pb.PbList<SubscribeMyMatchmakingStatusRequest>();
  @$core.pragma('dart2js:noInline')
  static SubscribeMyMatchmakingStatusRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
          SubscribeMyMatchmakingStatusRequest>(create);
  static SubscribeMyMatchmakingStatusRequest? _defaultInstance;
}

class SubscribeMyMatchmakingStatusResponse extends $pb.GeneratedMessage {
  factory SubscribeMyMatchmakingStatusResponse({
    MatchmakingStatus? status,
    BuddyStatus? buddyStatus,
    Buddy? buddy,
  }) {
    final result = create();
    if (status != null) result.status = status;
    if (buddyStatus != null) result.buddyStatus = buddyStatus;
    if (buddy != null) result.buddy = buddy;
    return result;
  }

  SubscribeMyMatchmakingStatusResponse._();

  factory SubscribeMyMatchmakingStatusResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SubscribeMyMatchmakingStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubscribeMyMatchmakingStatusResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..e<MatchmakingStatus>(
        1, _omitFieldNames ? '' : 'status', $pb.PbFieldType.OE,
        defaultOrMaker: MatchmakingStatus.MATCHMAKING_STATUS_UNSPECIFIED,
        valueOf: MatchmakingStatus.valueOf,
        enumValues: MatchmakingStatus.values)
    ..e<BuddyStatus>(
        2, _omitFieldNames ? '' : 'buddyStatus', $pb.PbFieldType.OE,
        defaultOrMaker: BuddyStatus.BUDDY_STATUS_UNSPECIFIED,
        valueOf: BuddyStatus.valueOf,
        enumValues: BuddyStatus.values)
    ..aOM<Buddy>(3, _omitFieldNames ? '' : 'buddy', subBuilder: Buddy.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeMyMatchmakingStatusResponse clone() =>
      SubscribeMyMatchmakingStatusResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeMyMatchmakingStatusResponse copyWith(
          void Function(SubscribeMyMatchmakingStatusResponse) updates) =>
      super.copyWith((message) =>
              updates(message as SubscribeMyMatchmakingStatusResponse))
          as SubscribeMyMatchmakingStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SubscribeMyMatchmakingStatusResponse create() =>
      SubscribeMyMatchmakingStatusResponse._();
  @$core.override
  SubscribeMyMatchmakingStatusResponse createEmptyInstance() => create();
  static $pb.PbList<SubscribeMyMatchmakingStatusResponse> createRepeated() =>
      $pb.PbList<SubscribeMyMatchmakingStatusResponse>();
  @$core.pragma('dart2js:noInline')
  static SubscribeMyMatchmakingStatusResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
          SubscribeMyMatchmakingStatusResponse>(create);
  static SubscribeMyMatchmakingStatusResponse? _defaultInstance;

  @$pb.TagNumber(1)
  MatchmakingStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(MatchmakingStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  BuddyStatus get buddyStatus => $_getN(1);
  @$pb.TagNumber(2)
  set buddyStatus(BuddyStatus value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasBuddyStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearBuddyStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  Buddy get buddy => $_getN(2);
  @$pb.TagNumber(3)
  set buddy(Buddy value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasBuddy() => $_has(2);
  @$pb.TagNumber(3)
  void clearBuddy() => $_clearField(3);
  @$pb.TagNumber(3)
  Buddy ensureBuddy() => $_ensure(2);
}

class StartMatchmakingRequest extends $pb.GeneratedMessage {
  factory StartMatchmakingRequest() => create();

  StartMatchmakingRequest._();

  factory StartMatchmakingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StartMatchmakingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartMatchmakingRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartMatchmakingRequest clone() =>
      StartMatchmakingRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartMatchmakingRequest copyWith(
          void Function(StartMatchmakingRequest) updates) =>
      super.copyWith((message) => updates(message as StartMatchmakingRequest))
          as StartMatchmakingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StartMatchmakingRequest create() => StartMatchmakingRequest._();
  @$core.override
  StartMatchmakingRequest createEmptyInstance() => create();
  static $pb.PbList<StartMatchmakingRequest> createRepeated() =>
      $pb.PbList<StartMatchmakingRequest>();
  @$core.pragma('dart2js:noInline')
  static StartMatchmakingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartMatchmakingRequest>(create);
  static StartMatchmakingRequest? _defaultInstance;
}

class StartMatchmakingV2Request extends $pb.GeneratedMessage {
  factory StartMatchmakingV2Request({
    $core.double? latitude,
    $core.double? longitude,
  }) {
    final result = create();
    if (latitude != null) result.latitude = latitude;
    if (longitude != null) result.longitude = longitude;
    return result;
  }

  StartMatchmakingV2Request._();

  factory StartMatchmakingV2Request.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StartMatchmakingV2Request.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartMatchmakingV2Request',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..a<$core.double>(1, _omitFieldNames ? '' : 'latitude', $pb.PbFieldType.OD)
    ..a<$core.double>(2, _omitFieldNames ? '' : 'longitude', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartMatchmakingV2Request clone() =>
      StartMatchmakingV2Request()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartMatchmakingV2Request copyWith(
          void Function(StartMatchmakingV2Request) updates) =>
      super.copyWith((message) => updates(message as StartMatchmakingV2Request))
          as StartMatchmakingV2Request;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StartMatchmakingV2Request create() => StartMatchmakingV2Request._();
  @$core.override
  StartMatchmakingV2Request createEmptyInstance() => create();
  static $pb.PbList<StartMatchmakingV2Request> createRepeated() =>
      $pb.PbList<StartMatchmakingV2Request>();
  @$core.pragma('dart2js:noInline')
  static StartMatchmakingV2Request getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartMatchmakingV2Request>(create);
  static StartMatchmakingV2Request? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get latitude => $_getN(0);
  @$pb.TagNumber(1)
  set latitude($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLatitude() => $_has(0);
  @$pb.TagNumber(1)
  void clearLatitude() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get longitude => $_getN(1);
  @$pb.TagNumber(2)
  set longitude($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLongitude() => $_has(1);
  @$pb.TagNumber(2)
  void clearLongitude() => $_clearField(2);
}

class StartMatchmakingResponse extends $pb.GeneratedMessage {
  factory StartMatchmakingResponse({
    $core.String? partyId,
  }) {
    final result = create();
    if (partyId != null) result.partyId = partyId;
    return result;
  }

  StartMatchmakingResponse._();

  factory StartMatchmakingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StartMatchmakingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartMatchmakingResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'partyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartMatchmakingResponse clone() =>
      StartMatchmakingResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartMatchmakingResponse copyWith(
          void Function(StartMatchmakingResponse) updates) =>
      super.copyWith((message) => updates(message as StartMatchmakingResponse))
          as StartMatchmakingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StartMatchmakingResponse create() => StartMatchmakingResponse._();
  @$core.override
  StartMatchmakingResponse createEmptyInstance() => create();
  static $pb.PbList<StartMatchmakingResponse> createRepeated() =>
      $pb.PbList<StartMatchmakingResponse>();
  @$core.pragma('dart2js:noInline')
  static StartMatchmakingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartMatchmakingResponse>(create);
  static StartMatchmakingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get partyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set partyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPartyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPartyId() => $_clearField(1);
}

class CancelMatchmakingRequest extends $pb.GeneratedMessage {
  factory CancelMatchmakingRequest() => create();

  CancelMatchmakingRequest._();

  factory CancelMatchmakingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CancelMatchmakingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelMatchmakingRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelMatchmakingRequest clone() =>
      CancelMatchmakingRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelMatchmakingRequest copyWith(
          void Function(CancelMatchmakingRequest) updates) =>
      super.copyWith((message) => updates(message as CancelMatchmakingRequest))
          as CancelMatchmakingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CancelMatchmakingRequest create() => CancelMatchmakingRequest._();
  @$core.override
  CancelMatchmakingRequest createEmptyInstance() => create();
  static $pb.PbList<CancelMatchmakingRequest> createRepeated() =>
      $pb.PbList<CancelMatchmakingRequest>();
  @$core.pragma('dart2js:noInline')
  static CancelMatchmakingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelMatchmakingRequest>(create);
  static CancelMatchmakingRequest? _defaultInstance;
}

class CancelMatchmakingResponse extends $pb.GeneratedMessage {
  factory CancelMatchmakingResponse() => create();

  CancelMatchmakingResponse._();

  factory CancelMatchmakingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CancelMatchmakingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelMatchmakingResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelMatchmakingResponse clone() =>
      CancelMatchmakingResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelMatchmakingResponse copyWith(
          void Function(CancelMatchmakingResponse) updates) =>
      super.copyWith((message) => updates(message as CancelMatchmakingResponse))
          as CancelMatchmakingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CancelMatchmakingResponse create() => CancelMatchmakingResponse._();
  @$core.override
  CancelMatchmakingResponse createEmptyInstance() => create();
  static $pb.PbList<CancelMatchmakingResponse> createRepeated() =>
      $pb.PbList<CancelMatchmakingResponse>();
  @$core.pragma('dart2js:noInline')
  static CancelMatchmakingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelMatchmakingResponse>(create);
  static CancelMatchmakingResponse? _defaultInstance;
}

class SubscribeWaitingUserCountRequest extends $pb.GeneratedMessage {
  factory SubscribeWaitingUserCountRequest({
    $core.double? latitude,
    $core.double? longitude,
  }) {
    final result = create();
    if (latitude != null) result.latitude = latitude;
    if (longitude != null) result.longitude = longitude;
    return result;
  }

  SubscribeWaitingUserCountRequest._();

  factory SubscribeWaitingUserCountRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SubscribeWaitingUserCountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubscribeWaitingUserCountRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..a<$core.double>(1, _omitFieldNames ? '' : 'latitude', $pb.PbFieldType.OD)
    ..a<$core.double>(2, _omitFieldNames ? '' : 'longitude', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeWaitingUserCountRequest clone() =>
      SubscribeWaitingUserCountRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeWaitingUserCountRequest copyWith(
          void Function(SubscribeWaitingUserCountRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SubscribeWaitingUserCountRequest))
          as SubscribeWaitingUserCountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SubscribeWaitingUserCountRequest create() =>
      SubscribeWaitingUserCountRequest._();
  @$core.override
  SubscribeWaitingUserCountRequest createEmptyInstance() => create();
  static $pb.PbList<SubscribeWaitingUserCountRequest> createRepeated() =>
      $pb.PbList<SubscribeWaitingUserCountRequest>();
  @$core.pragma('dart2js:noInline')
  static SubscribeWaitingUserCountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubscribeWaitingUserCountRequest>(
          create);
  static SubscribeWaitingUserCountRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get latitude => $_getN(0);
  @$pb.TagNumber(1)
  set latitude($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLatitude() => $_has(0);
  @$pb.TagNumber(1)
  void clearLatitude() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get longitude => $_getN(1);
  @$pb.TagNumber(2)
  set longitude($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLongitude() => $_has(1);
  @$pb.TagNumber(2)
  void clearLongitude() => $_clearField(2);
}

class SubscribeWaitingUserCountResponse extends $pb.GeneratedMessage {
  factory SubscribeWaitingUserCountResponse({
    $core.int? waitingUserCount,
    $0.Timestamp? countedAt,
  }) {
    final result = create();
    if (waitingUserCount != null) result.waitingUserCount = waitingUserCount;
    if (countedAt != null) result.countedAt = countedAt;
    return result;
  }

  SubscribeWaitingUserCountResponse._();

  factory SubscribeWaitingUserCountResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SubscribeWaitingUserCountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubscribeWaitingUserCountResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..a<$core.int>(
        1, _omitFieldNames ? '' : 'waitingUserCount', $pb.PbFieldType.OU3)
    ..aOM<$0.Timestamp>(2, _omitFieldNames ? '' : 'countedAt',
        subBuilder: $0.Timestamp.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeWaitingUserCountResponse clone() =>
      SubscribeWaitingUserCountResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeWaitingUserCountResponse copyWith(
          void Function(SubscribeWaitingUserCountResponse) updates) =>
      super.copyWith((message) =>
              updates(message as SubscribeWaitingUserCountResponse))
          as SubscribeWaitingUserCountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SubscribeWaitingUserCountResponse create() =>
      SubscribeWaitingUserCountResponse._();
  @$core.override
  SubscribeWaitingUserCountResponse createEmptyInstance() => create();
  static $pb.PbList<SubscribeWaitingUserCountResponse> createRepeated() =>
      $pb.PbList<SubscribeWaitingUserCountResponse>();
  @$core.pragma('dart2js:noInline')
  static SubscribeWaitingUserCountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubscribeWaitingUserCountResponse>(
          create);
  static SubscribeWaitingUserCountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get waitingUserCount => $_getIZ(0);
  @$pb.TagNumber(1)
  set waitingUserCount($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWaitingUserCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearWaitingUserCount() => $_clearField(1);

  @$pb.TagNumber(2)
  $0.Timestamp get countedAt => $_getN(1);
  @$pb.TagNumber(2)
  set countedAt($0.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasCountedAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearCountedAt() => $_clearField(2);
  @$pb.TagNumber(2)
  $0.Timestamp ensureCountedAt() => $_ensure(1);
}

/// buddy機能
class Buddy extends $pb.GeneratedMessage {
  factory Buddy({
    $core.String? buddyId,
    $core.String? buddyUserId,
  }) {
    final result = create();
    if (buddyId != null) result.buddyId = buddyId;
    if (buddyUserId != null) result.buddyUserId = buddyUserId;
    return result;
  }

  Buddy._();

  factory Buddy.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Buddy.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Buddy',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'buddyId')
    ..aOS(2, _omitFieldNames ? '' : 'buddyUserId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Buddy clone() => Buddy()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Buddy copyWith(void Function(Buddy) updates) =>
      super.copyWith((message) => updates(message as Buddy)) as Buddy;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Buddy create() => Buddy._();
  @$core.override
  Buddy createEmptyInstance() => create();
  static $pb.PbList<Buddy> createRepeated() => $pb.PbList<Buddy>();
  @$core.pragma('dart2js:noInline')
  static Buddy getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Buddy>(create);
  static Buddy? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get buddyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set buddyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBuddyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearBuddyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get buddyUserId => $_getSZ(1);
  @$pb.TagNumber(2)
  set buddyUserId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBuddyUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearBuddyUserId() => $_clearField(2);
}

class CreateMyInviteCodeRequest extends $pb.GeneratedMessage {
  factory CreateMyInviteCodeRequest({
    $core.double? latitude,
    $core.double? longitude,
  }) {
    final result = create();
    if (latitude != null) result.latitude = latitude;
    if (longitude != null) result.longitude = longitude;
    return result;
  }

  CreateMyInviteCodeRequest._();

  factory CreateMyInviteCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateMyInviteCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateMyInviteCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..a<$core.double>(1, _omitFieldNames ? '' : 'latitude', $pb.PbFieldType.OD)
    ..a<$core.double>(2, _omitFieldNames ? '' : 'longitude', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyInviteCodeRequest clone() =>
      CreateMyInviteCodeRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyInviteCodeRequest copyWith(
          void Function(CreateMyInviteCodeRequest) updates) =>
      super.copyWith((message) => updates(message as CreateMyInviteCodeRequest))
          as CreateMyInviteCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateMyInviteCodeRequest create() => CreateMyInviteCodeRequest._();
  @$core.override
  CreateMyInviteCodeRequest createEmptyInstance() => create();
  static $pb.PbList<CreateMyInviteCodeRequest> createRepeated() =>
      $pb.PbList<CreateMyInviteCodeRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateMyInviteCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateMyInviteCodeRequest>(create);
  static CreateMyInviteCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get latitude => $_getN(0);
  @$pb.TagNumber(1)
  set latitude($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLatitude() => $_has(0);
  @$pb.TagNumber(1)
  void clearLatitude() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get longitude => $_getN(1);
  @$pb.TagNumber(2)
  set longitude($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLongitude() => $_has(1);
  @$pb.TagNumber(2)
  void clearLongitude() => $_clearField(2);
}

class CreateMyInviteCodeResponse extends $pb.GeneratedMessage {
  factory CreateMyInviteCodeResponse({
    $core.String? code,
    $0.Timestamp? expiresAt,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (expiresAt != null) result.expiresAt = expiresAt;
    return result;
  }

  CreateMyInviteCodeResponse._();

  factory CreateMyInviteCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateMyInviteCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateMyInviteCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aOM<$0.Timestamp>(2, _omitFieldNames ? '' : 'expiresAt',
        subBuilder: $0.Timestamp.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyInviteCodeResponse clone() =>
      CreateMyInviteCodeResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyInviteCodeResponse copyWith(
          void Function(CreateMyInviteCodeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateMyInviteCodeResponse))
          as CreateMyInviteCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateMyInviteCodeResponse create() => CreateMyInviteCodeResponse._();
  @$core.override
  CreateMyInviteCodeResponse createEmptyInstance() => create();
  static $pb.PbList<CreateMyInviteCodeResponse> createRepeated() =>
      $pb.PbList<CreateMyInviteCodeResponse>();
  @$core.pragma('dart2js:noInline')
  static CreateMyInviteCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateMyInviteCodeResponse>(create);
  static CreateMyInviteCodeResponse? _defaultInstance;

  /// 6桁のコード、QRにも使用
  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  /// この招待コードが利用可能な期限。
  @$pb.TagNumber(2)
  $0.Timestamp get expiresAt => $_getN(1);
  @$pb.TagNumber(2)
  set expiresAt($0.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasExpiresAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpiresAt() => $_clearField(2);
  @$pb.TagNumber(2)
  $0.Timestamp ensureExpiresAt() => $_ensure(1);
}

class CreateBuddyByInviteCodeRequest extends $pb.GeneratedMessage {
  factory CreateBuddyByInviteCodeRequest({
    $core.String? code,
    $core.double? latitude,
    $core.double? longitude,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (latitude != null) result.latitude = latitude;
    if (longitude != null) result.longitude = longitude;
    return result;
  }

  CreateBuddyByInviteCodeRequest._();

  factory CreateBuddyByInviteCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateBuddyByInviteCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBuddyByInviteCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..a<$core.double>(2, _omitFieldNames ? '' : 'latitude', $pb.PbFieldType.OD)
    ..a<$core.double>(3, _omitFieldNames ? '' : 'longitude', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyByInviteCodeRequest clone() =>
      CreateBuddyByInviteCodeRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyByInviteCodeRequest copyWith(
          void Function(CreateBuddyByInviteCodeRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateBuddyByInviteCodeRequest))
          as CreateBuddyByInviteCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateBuddyByInviteCodeRequest create() =>
      CreateBuddyByInviteCodeRequest._();
  @$core.override
  CreateBuddyByInviteCodeRequest createEmptyInstance() => create();
  static $pb.PbList<CreateBuddyByInviteCodeRequest> createRepeated() =>
      $pb.PbList<CreateBuddyByInviteCodeRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateBuddyByInviteCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBuddyByInviteCodeRequest>(create);
  static CreateBuddyByInviteCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get latitude => $_getN(1);
  @$pb.TagNumber(2)
  set latitude($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLatitude() => $_has(1);
  @$pb.TagNumber(2)
  void clearLatitude() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get longitude => $_getN(2);
  @$pb.TagNumber(3)
  set longitude($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLongitude() => $_has(2);
  @$pb.TagNumber(3)
  void clearLongitude() => $_clearField(3);
}

class CreateBuddyByInviteCodeResponse extends $pb.GeneratedMessage {
  factory CreateBuddyByInviteCodeResponse({
    Buddy? buddy,
  }) {
    final result = create();
    if (buddy != null) result.buddy = buddy;
    return result;
  }

  CreateBuddyByInviteCodeResponse._();

  factory CreateBuddyByInviteCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateBuddyByInviteCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBuddyByInviteCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..aOM<Buddy>(1, _omitFieldNames ? '' : 'buddy', subBuilder: Buddy.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyByInviteCodeResponse clone() =>
      CreateBuddyByInviteCodeResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyByInviteCodeResponse copyWith(
          void Function(CreateBuddyByInviteCodeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateBuddyByInviteCodeResponse))
          as CreateBuddyByInviteCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateBuddyByInviteCodeResponse create() =>
      CreateBuddyByInviteCodeResponse._();
  @$core.override
  CreateBuddyByInviteCodeResponse createEmptyInstance() => create();
  static $pb.PbList<CreateBuddyByInviteCodeResponse> createRepeated() =>
      $pb.PbList<CreateBuddyByInviteCodeResponse>();
  @$core.pragma('dart2js:noInline')
  static CreateBuddyByInviteCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBuddyByInviteCodeResponse>(
          create);
  static CreateBuddyByInviteCodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Buddy get buddy => $_getN(0);
  @$pb.TagNumber(1)
  set buddy(Buddy value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBuddy() => $_has(0);
  @$pb.TagNumber(1)
  void clearBuddy() => $_clearField(1);
  @$pb.TagNumber(1)
  Buddy ensureBuddy() => $_ensure(0);
}

class DeleteMyBuddyRequest extends $pb.GeneratedMessage {
  factory DeleteMyBuddyRequest() => create();

  DeleteMyBuddyRequest._();

  factory DeleteMyBuddyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteMyBuddyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMyBuddyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMyBuddyRequest clone() =>
      DeleteMyBuddyRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMyBuddyRequest copyWith(void Function(DeleteMyBuddyRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteMyBuddyRequest))
          as DeleteMyBuddyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteMyBuddyRequest create() => DeleteMyBuddyRequest._();
  @$core.override
  DeleteMyBuddyRequest createEmptyInstance() => create();
  static $pb.PbList<DeleteMyBuddyRequest> createRepeated() =>
      $pb.PbList<DeleteMyBuddyRequest>();
  @$core.pragma('dart2js:noInline')
  static DeleteMyBuddyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMyBuddyRequest>(create);
  static DeleteMyBuddyRequest? _defaultInstance;
}

class DeleteMyBuddyResponse extends $pb.GeneratedMessage {
  factory DeleteMyBuddyResponse() => create();

  DeleteMyBuddyResponse._();

  factory DeleteMyBuddyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteMyBuddyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMyBuddyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMyBuddyResponse clone() =>
      DeleteMyBuddyResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMyBuddyResponse copyWith(
          void Function(DeleteMyBuddyResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteMyBuddyResponse))
          as DeleteMyBuddyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteMyBuddyResponse create() => DeleteMyBuddyResponse._();
  @$core.override
  DeleteMyBuddyResponse createEmptyInstance() => create();
  static $pb.PbList<DeleteMyBuddyResponse> createRepeated() =>
      $pb.PbList<DeleteMyBuddyResponse>();
  @$core.pragma('dart2js:noInline')
  static DeleteMyBuddyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMyBuddyResponse>(create);
  static DeleteMyBuddyResponse? _defaultInstance;
}

class MatchmakingServiceApi {
  final $pb.RpcClient _client;

  MatchmakingServiceApi(this._client);

  $async.Future<GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
          $pb.ClientContext? ctx, GetMyMatchmakingStatusRequest request) =>
      _client.invoke<GetMyMatchmakingStatusResponse>(ctx, 'MatchmakingService',
          'GetMyMatchmakingStatus', request, GetMyMatchmakingStatusResponse());
  $async.Future<StartMatchmakingResponse> startMatchmaking(
          $pb.ClientContext? ctx, StartMatchmakingRequest request) =>
      _client.invoke<StartMatchmakingResponse>(ctx, 'MatchmakingService',
          'StartMatchmaking', request, StartMatchmakingResponse());
  $async.Future<StartMatchmakingResponse> startMatchmakingV2(
          $pb.ClientContext? ctx, StartMatchmakingV2Request request) =>
      _client.invoke<StartMatchmakingResponse>(ctx, 'MatchmakingService',
          'StartMatchmakingV2', request, StartMatchmakingResponse());
  $async.Future<CancelMatchmakingResponse> cancelMatchmaking(
          $pb.ClientContext? ctx, CancelMatchmakingRequest request) =>
      _client.invoke<CancelMatchmakingResponse>(ctx, 'MatchmakingService',
          'CancelMatchmaking', request, CancelMatchmakingResponse());
  $async.Future<SubscribeMyMatchmakingStatusResponse>
      subscribeMyMatchmakingStatus($pb.ClientContext? ctx,
              SubscribeMyMatchmakingStatusRequest request) =>
          _client.invoke<SubscribeMyMatchmakingStatusResponse>(
              ctx,
              'MatchmakingService',
              'SubscribeMyMatchmakingStatus',
              request,
              SubscribeMyMatchmakingStatusResponse());
  $async.Future<SubscribeWaitingUserCountResponse> subscribeWaitingUserCount(
          $pb.ClientContext? ctx, SubscribeWaitingUserCountRequest request) =>
      _client.invoke<SubscribeWaitingUserCountResponse>(
          ctx,
          'MatchmakingService',
          'SubscribeWaitingUserCount',
          request,
          SubscribeWaitingUserCountResponse());

  /// buddy機能
  $async.Future<CreateMyInviteCodeResponse> createMyInviteCode(
          $pb.ClientContext? ctx, CreateMyInviteCodeRequest request) =>
      _client.invoke<CreateMyInviteCodeResponse>(ctx, 'MatchmakingService',
          'CreateMyInviteCode', request, CreateMyInviteCodeResponse());
  $async.Future<CreateBuddyByInviteCodeResponse> createBuddyByInviteCode(
          $pb.ClientContext? ctx, CreateBuddyByInviteCodeRequest request) =>
      _client.invoke<CreateBuddyByInviteCodeResponse>(
          ctx,
          'MatchmakingService',
          'CreateBuddyByInviteCode',
          request,
          CreateBuddyByInviteCodeResponse());
  $async.Future<DeleteMyBuddyResponse> deleteMyBuddy(
          $pb.ClientContext? ctx, DeleteMyBuddyRequest request) =>
      _client.invoke<DeleteMyBuddyResponse>(ctx, 'MatchmakingService',
          'DeleteMyBuddy', request, DeleteMyBuddyResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
