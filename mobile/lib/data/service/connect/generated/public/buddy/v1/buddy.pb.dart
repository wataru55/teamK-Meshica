// This is a generated file - do not edit.
//
// Generated from public/buddy/v1/buddy.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.buddy.v1'),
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

class CreateBuddyRequest extends $pb.GeneratedMessage {
  factory CreateBuddyRequest({
    $core.String? buddyUserId,
  }) {
    final result = create();
    if (buddyUserId != null) result.buddyUserId = buddyUserId;
    return result;
  }

  CreateBuddyRequest._();

  factory CreateBuddyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateBuddyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBuddyRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.buddy.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'buddyUserId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyRequest clone() => CreateBuddyRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyRequest copyWith(void Function(CreateBuddyRequest) updates) =>
      super.copyWith((message) => updates(message as CreateBuddyRequest))
          as CreateBuddyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateBuddyRequest create() => CreateBuddyRequest._();
  @$core.override
  CreateBuddyRequest createEmptyInstance() => create();
  static $pb.PbList<CreateBuddyRequest> createRepeated() =>
      $pb.PbList<CreateBuddyRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateBuddyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBuddyRequest>(create);
  static CreateBuddyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get buddyUserId => $_getSZ(0);
  @$pb.TagNumber(1)
  set buddyUserId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBuddyUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearBuddyUserId() => $_clearField(1);
}

class CreateBuddyResponse extends $pb.GeneratedMessage {
  factory CreateBuddyResponse({
    Buddy? buddy,
  }) {
    final result = create();
    if (buddy != null) result.buddy = buddy;
    return result;
  }

  CreateBuddyResponse._();

  factory CreateBuddyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateBuddyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBuddyResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.buddy.v1'),
      createEmptyInstance: create)
    ..aOM<Buddy>(1, _omitFieldNames ? '' : 'buddy', subBuilder: Buddy.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyResponse clone() => CreateBuddyResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBuddyResponse copyWith(void Function(CreateBuddyResponse) updates) =>
      super.copyWith((message) => updates(message as CreateBuddyResponse))
          as CreateBuddyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateBuddyResponse create() => CreateBuddyResponse._();
  @$core.override
  CreateBuddyResponse createEmptyInstance() => create();
  static $pb.PbList<CreateBuddyResponse> createRepeated() =>
      $pb.PbList<CreateBuddyResponse>();
  @$core.pragma('dart2js:noInline')
  static CreateBuddyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBuddyResponse>(create);
  static CreateBuddyResponse? _defaultInstance;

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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.buddy.v1'),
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.buddy.v1'),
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

class GetMyBuddyRequest extends $pb.GeneratedMessage {
  factory GetMyBuddyRequest() => create();

  GetMyBuddyRequest._();

  factory GetMyBuddyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMyBuddyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMyBuddyRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.buddy.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyBuddyRequest clone() => GetMyBuddyRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyBuddyRequest copyWith(void Function(GetMyBuddyRequest) updates) =>
      super.copyWith((message) => updates(message as GetMyBuddyRequest))
          as GetMyBuddyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMyBuddyRequest create() => GetMyBuddyRequest._();
  @$core.override
  GetMyBuddyRequest createEmptyInstance() => create();
  static $pb.PbList<GetMyBuddyRequest> createRepeated() =>
      $pb.PbList<GetMyBuddyRequest>();
  @$core.pragma('dart2js:noInline')
  static GetMyBuddyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMyBuddyRequest>(create);
  static GetMyBuddyRequest? _defaultInstance;
}

class GetMyBuddyResponse extends $pb.GeneratedMessage {
  factory GetMyBuddyResponse({
    $core.bool? hasBuddy,
    Buddy? buddy_2,
  }) {
    final result = create();
    if (hasBuddy != null) result.hasBuddy = hasBuddy;
    if (buddy_2 != null) result.buddy_2 = buddy_2;
    return result;
  }

  GetMyBuddyResponse._();

  factory GetMyBuddyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMyBuddyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMyBuddyResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.buddy.v1'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'hasBuddy')
    ..aOM<Buddy>(2, _omitFieldNames ? '' : 'buddy', subBuilder: Buddy.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyBuddyResponse clone() => GetMyBuddyResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyBuddyResponse copyWith(void Function(GetMyBuddyResponse) updates) =>
      super.copyWith((message) => updates(message as GetMyBuddyResponse))
          as GetMyBuddyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMyBuddyResponse create() => GetMyBuddyResponse._();
  @$core.override
  GetMyBuddyResponse createEmptyInstance() => create();
  static $pb.PbList<GetMyBuddyResponse> createRepeated() =>
      $pb.PbList<GetMyBuddyResponse>();
  @$core.pragma('dart2js:noInline')
  static GetMyBuddyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMyBuddyResponse>(create);
  static GetMyBuddyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get hasBuddy => $_getBF(0);
  @$pb.TagNumber(1)
  set hasBuddy($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHasBuddy() => $_has(0);
  @$pb.TagNumber(1)
  void clearHasBuddy() => $_clearField(1);

  @$pb.TagNumber(2)
  Buddy get buddy_2 => $_getN(1);
  @$pb.TagNumber(2)
  set buddy_2(Buddy value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasBuddy_2() => $_has(1);
  @$pb.TagNumber(2)
  void clearBuddy_2() => $_clearField(2);
  @$pb.TagNumber(2)
  Buddy ensureBuddy_2() => $_ensure(1);
}

class BuddyServiceApi {
  final $pb.RpcClient _client;

  BuddyServiceApi(this._client);

  $async.Future<CreateBuddyResponse> createBuddy(
          $pb.ClientContext? ctx, CreateBuddyRequest request) =>
      _client.invoke<CreateBuddyResponse>(
          ctx, 'BuddyService', 'CreateBuddy', request, CreateBuddyResponse());
  $async.Future<DeleteMyBuddyResponse> deleteMyBuddy(
          $pb.ClientContext? ctx, DeleteMyBuddyRequest request) =>
      _client.invoke<DeleteMyBuddyResponse>(ctx, 'BuddyService',
          'DeleteMyBuddy', request, DeleteMyBuddyResponse());
  $async.Future<GetMyBuddyResponse> getMyBuddy(
          $pb.ClientContext? ctx, GetMyBuddyRequest request) =>
      _client.invoke<GetMyBuddyResponse>(
          ctx, 'BuddyService', 'GetMyBuddy', request, GetMyBuddyResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
