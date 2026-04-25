// This is a generated file - do not edit.
//
// Generated from public/auth/v1/identity.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'identity.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'identity.pbenum.dart';

class Identity extends $pb.GeneratedMessage {
  factory Identity({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  Identity._();

  factory Identity.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Identity.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Identity',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'public.auth.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Identity clone() => Identity()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Identity copyWith(void Function(Identity) updates) =>
      super.copyWith((message) => updates(message as Identity)) as Identity;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Identity create() => Identity._();
  @$core.override
  Identity createEmptyInstance() => create();
  static $pb.PbList<Identity> createRepeated() => $pb.PbList<Identity>();
  @$core.pragma('dart2js:noInline')
  static Identity getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Identity>(create);
  static Identity? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class StartLoginRequest extends $pb.GeneratedMessage {
  factory StartLoginRequest({
    $core.String? email,
    $core.String? pkceCodeChallenge,
    PkceCodeChallengeMethod? pkceCodeChallengeMethod,
  }) {
    final result = create();
    if (email != null) result.email = email;
    if (pkceCodeChallenge != null) result.pkceCodeChallenge = pkceCodeChallenge;
    if (pkceCodeChallengeMethod != null)
      result.pkceCodeChallengeMethod = pkceCodeChallengeMethod;
    return result;
  }

  StartLoginRequest._();

  factory StartLoginRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StartLoginRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartLoginRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'public.auth.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'pkceCodeChallenge')
    ..e<PkceCodeChallengeMethod>(
        3, _omitFieldNames ? '' : 'pkceCodeChallengeMethod', $pb.PbFieldType.OE,
        defaultOrMaker:
            PkceCodeChallengeMethod.PKCE_CODE_CHALLENGE_METHOD_UNSPECIFIED,
        valueOf: PkceCodeChallengeMethod.valueOf,
        enumValues: PkceCodeChallengeMethod.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartLoginRequest clone() => StartLoginRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartLoginRequest copyWith(void Function(StartLoginRequest) updates) =>
      super.copyWith((message) => updates(message as StartLoginRequest))
          as StartLoginRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StartLoginRequest create() => StartLoginRequest._();
  @$core.override
  StartLoginRequest createEmptyInstance() => create();
  static $pb.PbList<StartLoginRequest> createRepeated() =>
      $pb.PbList<StartLoginRequest>();
  @$core.pragma('dart2js:noInline')
  static StartLoginRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartLoginRequest>(create);
  static StartLoginRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get pkceCodeChallenge => $_getSZ(1);
  @$pb.TagNumber(2)
  set pkceCodeChallenge($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPkceCodeChallenge() => $_has(1);
  @$pb.TagNumber(2)
  void clearPkceCodeChallenge() => $_clearField(2);

  @$pb.TagNumber(3)
  PkceCodeChallengeMethod get pkceCodeChallengeMethod => $_getN(2);
  @$pb.TagNumber(3)
  set pkceCodeChallengeMethod(PkceCodeChallengeMethod value) =>
      $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPkceCodeChallengeMethod() => $_has(2);
  @$pb.TagNumber(3)
  void clearPkceCodeChallengeMethod() => $_clearField(3);
}

class StartLoginResponse extends $pb.GeneratedMessage {
  factory StartLoginResponse({
    $core.String? authorizationUrl,
    $core.String? tokenEndpoint,
    $core.String? clientId,
  }) {
    final result = create();
    if (authorizationUrl != null) result.authorizationUrl = authorizationUrl;
    if (tokenEndpoint != null) result.tokenEndpoint = tokenEndpoint;
    if (clientId != null) result.clientId = clientId;
    return result;
  }

  StartLoginResponse._();

  factory StartLoginResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StartLoginResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartLoginResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'public.auth.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'authorizationUrl')
    ..aOS(2, _omitFieldNames ? '' : 'tokenEndpoint')
    ..aOS(3, _omitFieldNames ? '' : 'clientId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartLoginResponse clone() => StartLoginResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartLoginResponse copyWith(void Function(StartLoginResponse) updates) =>
      super.copyWith((message) => updates(message as StartLoginResponse))
          as StartLoginResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StartLoginResponse create() => StartLoginResponse._();
  @$core.override
  StartLoginResponse createEmptyInstance() => create();
  static $pb.PbList<StartLoginResponse> createRepeated() =>
      $pb.PbList<StartLoginResponse>();
  @$core.pragma('dart2js:noInline')
  static StartLoginResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartLoginResponse>(create);
  static StartLoginResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get authorizationUrl => $_getSZ(0);
  @$pb.TagNumber(1)
  set authorizationUrl($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthorizationUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthorizationUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tokenEndpoint => $_getSZ(1);
  @$pb.TagNumber(2)
  set tokenEndpoint($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTokenEndpoint() => $_has(1);
  @$pb.TagNumber(2)
  void clearTokenEndpoint() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get clientId => $_getSZ(2);
  @$pb.TagNumber(3)
  set clientId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasClientId() => $_has(2);
  @$pb.TagNumber(3)
  void clearClientId() => $_clearField(3);
}

class SyncIdentityRequest extends $pb.GeneratedMessage {
  factory SyncIdentityRequest() => create();

  SyncIdentityRequest._();

  factory SyncIdentityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncIdentityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncIdentityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'public.auth.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncIdentityRequest clone() => SyncIdentityRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncIdentityRequest copyWith(void Function(SyncIdentityRequest) updates) =>
      super.copyWith((message) => updates(message as SyncIdentityRequest))
          as SyncIdentityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncIdentityRequest create() => SyncIdentityRequest._();
  @$core.override
  SyncIdentityRequest createEmptyInstance() => create();
  static $pb.PbList<SyncIdentityRequest> createRepeated() =>
      $pb.PbList<SyncIdentityRequest>();
  @$core.pragma('dart2js:noInline')
  static SyncIdentityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncIdentityRequest>(create);
  static SyncIdentityRequest? _defaultInstance;
}

class SyncIdentityResponse extends $pb.GeneratedMessage {
  factory SyncIdentityResponse({
    Identity? identity,
    $core.bool? isNewUser,
  }) {
    final result = create();
    if (identity != null) result.identity = identity;
    if (isNewUser != null) result.isNewUser = isNewUser;
    return result;
  }

  SyncIdentityResponse._();

  factory SyncIdentityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncIdentityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncIdentityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'public.auth.v1'),
      createEmptyInstance: create)
    ..aOM<Identity>(1, _omitFieldNames ? '' : 'identity',
        subBuilder: Identity.create)
    ..aOB(2, _omitFieldNames ? '' : 'isNewUser')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncIdentityResponse clone() =>
      SyncIdentityResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncIdentityResponse copyWith(void Function(SyncIdentityResponse) updates) =>
      super.copyWith((message) => updates(message as SyncIdentityResponse))
          as SyncIdentityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncIdentityResponse create() => SyncIdentityResponse._();
  @$core.override
  SyncIdentityResponse createEmptyInstance() => create();
  static $pb.PbList<SyncIdentityResponse> createRepeated() =>
      $pb.PbList<SyncIdentityResponse>();
  @$core.pragma('dart2js:noInline')
  static SyncIdentityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncIdentityResponse>(create);
  static SyncIdentityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Identity get identity => $_getN(0);
  @$pb.TagNumber(1)
  set identity(Identity value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasIdentity() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdentity() => $_clearField(1);
  @$pb.TagNumber(1)
  Identity ensureIdentity() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get isNewUser => $_getBF(1);
  @$pb.TagNumber(2)
  set isNewUser($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsNewUser() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsNewUser() => $_clearField(2);
}

class IdentityServiceApi {
  final $pb.RpcClient _client;

  IdentityServiceApi(this._client);

  $async.Future<StartLoginResponse> startLogin(
          $pb.ClientContext? ctx, StartLoginRequest request) =>
      _client.invoke<StartLoginResponse>(
          ctx, 'IdentityService', 'StartLogin', request, StartLoginResponse());
  $async.Future<SyncIdentityResponse> syncIdentity(
          $pb.ClientContext? ctx, SyncIdentityRequest request) =>
      _client.invoke<SyncIdentityResponse>(ctx, 'IdentityService',
          'SyncIdentity', request, SyncIdentityResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
