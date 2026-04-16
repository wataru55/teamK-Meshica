// This is a generated file - do not edit.
//
// Generated from public/user_social/v1/user_social.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/empty.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// nullの時は、更新しない。
class UpdateMyProfileRequest extends $pb.GeneratedMessage {
  factory UpdateMyProfileRequest({
    $core.String? bio,
    $core.String? avatarPath,
  }) {
    final result = create();
    if (bio != null) result.bio = bio;
    if (avatarPath != null) result.avatarPath = avatarPath;
    return result;
  }

  UpdateMyProfileRequest._();

  factory UpdateMyProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateMyProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMyProfileRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.user_social.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'bio')
    ..aOS(2, _omitFieldNames ? '' : 'avatarPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileRequest copyWith(
          void Function(UpdateMyProfileRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateMyProfileRequest))
          as UpdateMyProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateMyProfileRequest create() => UpdateMyProfileRequest._();
  @$core.override
  UpdateMyProfileRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateMyProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMyProfileRequest>(create);
  static UpdateMyProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bio => $_getSZ(0);
  @$pb.TagNumber(1)
  set bio($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBio() => $_has(0);
  @$pb.TagNumber(1)
  void clearBio() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get avatarPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set avatarPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAvatarPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearAvatarPath() => $_clearField(2);
}

class GetUserProfileRequest extends $pb.GeneratedMessage {
  factory GetUserProfileRequest({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  GetUserProfileRequest._();

  factory GetUserProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetUserProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserProfileRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.user_social.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileRequest copyWith(
          void Function(GetUserProfileRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserProfileRequest))
          as GetUserProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetUserProfileRequest create() => GetUserProfileRequest._();
  @$core.override
  GetUserProfileRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetUserProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserProfileRequest>(create);
  static GetUserProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class GetUserProfileResponse extends $pb.GeneratedMessage {
  factory GetUserProfileResponse({
    $core.String? userId,
    $core.String? name,
    $core.String? bio,
    $core.String? avatarPath,
    Org? org,
    $core.bool? isLoginUser,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    if (name != null) result.name = name;
    if (bio != null) result.bio = bio;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (org != null) result.org = org;
    if (isLoginUser != null) result.isLoginUser = isLoginUser;
    return result;
  }

  GetUserProfileResponse._();

  factory GetUserProfileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetUserProfileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserProfileResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.user_social.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'bio')
    ..aOS(4, _omitFieldNames ? '' : 'avatarPath')
    ..aOM<Org>(5, _omitFieldNames ? '' : 'org', subBuilder: Org.create)
    ..aOB(6, _omitFieldNames ? '' : 'isLoginUser')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileResponse copyWith(
          void Function(GetUserProfileResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserProfileResponse))
          as GetUserProfileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetUserProfileResponse create() => GetUserProfileResponse._();
  @$core.override
  GetUserProfileResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetUserProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserProfileResponse>(create);
  static GetUserProfileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get bio => $_getSZ(2);
  @$pb.TagNumber(3)
  set bio($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBio() => $_has(2);
  @$pb.TagNumber(3)
  void clearBio() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get avatarPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set avatarPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatarPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatarPath() => $_clearField(4);

  @$pb.TagNumber(5)
  Org get org => $_getN(4);
  @$pb.TagNumber(5)
  set org(Org value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasOrg() => $_has(4);
  @$pb.TagNumber(5)
  void clearOrg() => $_clearField(5);
  @$pb.TagNumber(5)
  Org ensureOrg() => $_ensure(4);

  @$pb.TagNumber(6)
  $core.bool get isLoginUser => $_getBF(5);
  @$pb.TagNumber(6)
  set isLoginUser($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsLoginUser() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsLoginUser() => $_clearField(6);
}

class Org extends $pb.GeneratedMessage {
  factory Org({
    $core.String? orgName,
    $core.Iterable<$core.String>? departments,
  }) {
    final result = create();
    if (orgName != null) result.orgName = orgName;
    if (departments != null) result.departments.addAll(departments);
    return result;
  }

  Org._();

  factory Org.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Org.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Org',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.user_social.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'orgName')
    ..pPS(2, _omitFieldNames ? '' : 'departments')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Org clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Org copyWith(void Function(Org) updates) =>
      super.copyWith((message) => updates(message as Org)) as Org;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Org create() => Org._();
  @$core.override
  Org createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Org getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Org>(create);
  static Org? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get orgName => $_getSZ(0);
  @$pb.TagNumber(1)
  set orgName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOrgName() => $_has(0);
  @$pb.TagNumber(1)
  void clearOrgName() => $_clearField(1);

  /// departmentsの0番目が親
  /// 例：[AI事業本部、AIShift]
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get departments => $_getList(1);
}

class UserSocialServiceApi {
  final $pb.RpcClient _client;

  UserSocialServiceApi(this._client);

  $async.Future<$0.Empty> updateMyProfile(
          $pb.ClientContext? ctx, UpdateMyProfileRequest request) =>
      _client.invoke<$0.Empty>(
          ctx, 'UserSocialService', 'UpdateMyProfile', request, $0.Empty());
  $async.Future<GetUserProfileResponse> getUserProfile(
          $pb.ClientContext? ctx, GetUserProfileRequest request) =>
      _client.invoke<GetUserProfileResponse>(ctx, 'UserSocialService',
          'GetUserProfile', request, GetUserProfileResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
