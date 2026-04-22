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

import 'package:fixnum/fixnum.dart' as $fixnum;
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
  }) {
    final result = create();
    if (authorizationUrl != null) result.authorizationUrl = authorizationUrl;
    if (tokenEndpoint != null) result.tokenEndpoint = tokenEndpoint;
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
}

class CompleteLoginRequest extends $pb.GeneratedMessage {
  factory CompleteLoginRequest({
    $core.String? idToken,
    $core.String? accessToken,
    $core.String? refreshToken,
  }) {
    final result = create();
    if (idToken != null) result.idToken = idToken;
    if (accessToken != null) result.accessToken = accessToken;
    if (refreshToken != null) result.refreshToken = refreshToken;
    return result;
  }

  CompleteLoginRequest._();

  factory CompleteLoginRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CompleteLoginRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompleteLoginRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'public.auth.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'idToken')
    ..aOS(2, _omitFieldNames ? '' : 'accessToken')
    ..aOS(3, _omitFieldNames ? '' : 'refreshToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteLoginRequest clone() =>
      CompleteLoginRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteLoginRequest copyWith(void Function(CompleteLoginRequest) updates) =>
      super.copyWith((message) => updates(message as CompleteLoginRequest))
          as CompleteLoginRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CompleteLoginRequest create() => CompleteLoginRequest._();
  @$core.override
  CompleteLoginRequest createEmptyInstance() => create();
  static $pb.PbList<CompleteLoginRequest> createRepeated() =>
      $pb.PbList<CompleteLoginRequest>();
  @$core.pragma('dart2js:noInline')
  static CompleteLoginRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompleteLoginRequest>(create);
  static CompleteLoginRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get idToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set idToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get accessToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set accessToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccessToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccessToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get refreshToken => $_getSZ(2);
  @$pb.TagNumber(3)
  set refreshToken($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRefreshToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearRefreshToken() => $_clearField(3);
}

class CompleteLoginResponse extends $pb.GeneratedMessage {
  factory CompleteLoginResponse({
    Identity? identity,
    $core.String? bearerToken,
    $fixnum.Int64? bearerTokenExpiresAtUnixMs,
  }) {
    final result = create();
    if (identity != null) result.identity = identity;
    if (bearerToken != null) result.bearerToken = bearerToken;
    if (bearerTokenExpiresAtUnixMs != null)
      result.bearerTokenExpiresAtUnixMs = bearerTokenExpiresAtUnixMs;
    return result;
  }

  CompleteLoginResponse._();

  factory CompleteLoginResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CompleteLoginResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompleteLoginResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'public.auth.v1'),
      createEmptyInstance: create)
    ..aOM<Identity>(1, _omitFieldNames ? '' : 'identity',
        subBuilder: Identity.create)
    ..aOS(2, _omitFieldNames ? '' : 'bearerToken')
    ..aInt64(3, _omitFieldNames ? '' : 'bearerTokenExpiresAtUnixMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteLoginResponse clone() =>
      CompleteLoginResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteLoginResponse copyWith(
          void Function(CompleteLoginResponse) updates) =>
      super.copyWith((message) => updates(message as CompleteLoginResponse))
          as CompleteLoginResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CompleteLoginResponse create() => CompleteLoginResponse._();
  @$core.override
  CompleteLoginResponse createEmptyInstance() => create();
  static $pb.PbList<CompleteLoginResponse> createRepeated() =>
      $pb.PbList<CompleteLoginResponse>();
  @$core.pragma('dart2js:noInline')
  static CompleteLoginResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompleteLoginResponse>(create);
  static CompleteLoginResponse? _defaultInstance;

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
  $core.String get bearerToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set bearerToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBearerToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearBearerToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get bearerTokenExpiresAtUnixMs => $_getI64(2);
  @$pb.TagNumber(3)
  set bearerTokenExpiresAtUnixMs($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBearerTokenExpiresAtUnixMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearBearerTokenExpiresAtUnixMs() => $_clearField(3);
}

class IdentityServiceApi {
  final $pb.RpcClient _client;

  IdentityServiceApi(this._client);

  /// メールアドレスから適切な Cognito User Pool を選び、
  /// PKCE challenge を含む Hosted UI の認可 URL を返す。
  $async.Future<StartLoginResponse> startLogin(
          $pb.ClientContext? ctx, StartLoginRequest request) =>
      _client.invoke<StartLoginResponse>(
          ctx, 'IdentityService', 'StartLogin', request, StartLoginResponse());

  /// モバイルアプリが Cognito から受け取った ID token を backend に渡し、
  /// backend 用の認証済みセッショントークンを受け取る。
  $async.Future<CompleteLoginResponse> completeLogin(
          $pb.ClientContext? ctx, CompleteLoginRequest request) =>
      _client.invoke<CompleteLoginResponse>(ctx, 'IdentityService',
          'CompleteLogin', request, CompleteLoginResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
