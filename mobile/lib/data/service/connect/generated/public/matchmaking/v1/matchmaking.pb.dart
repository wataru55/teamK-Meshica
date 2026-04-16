// This is a generated file - do not edit.
//
// Generated from public/matchmaking/v1/matchmaking.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class MatchmakingRequest extends $pb.GeneratedMessage {
  factory MatchmakingRequest({
    $core.String? requesterId,
  }) {
    final result = create();
    if (requesterId != null) result.requesterId = requesterId;
    return result;
  }

  MatchmakingRequest._();

  factory MatchmakingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MatchmakingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MatchmakingRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'requesterId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchmakingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchmakingRequest copyWith(void Function(MatchmakingRequest) updates) =>
      super.copyWith((message) => updates(message as MatchmakingRequest))
          as MatchmakingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MatchmakingRequest create() => MatchmakingRequest._();
  @$core.override
  MatchmakingRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MatchmakingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MatchmakingRequest>(create);
  static MatchmakingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requesterId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requesterId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequesterId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequesterId() => $_clearField(1);
}

class MatchmakingResult extends $pb.GeneratedMessage {
  factory MatchmakingResult({
    $core.String? matchId,
  }) {
    final result = create();
    if (matchId != null) result.matchId = matchId;
    return result;
  }

  MatchmakingResult._();

  factory MatchmakingResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MatchmakingResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MatchmakingResult',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.matchmaking.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'matchId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchmakingResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchmakingResult copyWith(void Function(MatchmakingResult) updates) =>
      super.copyWith((message) => updates(message as MatchmakingResult))
          as MatchmakingResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MatchmakingResult create() => MatchmakingResult._();
  @$core.override
  MatchmakingResult createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MatchmakingResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MatchmakingResult>(create);
  static MatchmakingResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get matchId => $_getSZ(0);
  @$pb.TagNumber(1)
  set matchId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMatchId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMatchId() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
