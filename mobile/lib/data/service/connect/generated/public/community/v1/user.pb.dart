// This is a generated file - do not edit.
//
// Generated from public/community/v1/user.proto.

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

import '../../../google/protobuf/timestamp.pb.dart' as $0;
import 'organization.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// nullの時は、更新しない。
class UpdateMyProfileRequest extends $pb.GeneratedMessage {
  factory UpdateMyProfileRequest({
    $core.String? name,
    $core.String? bio,
  }) {
    final result = create();
    if (name != null) result.name = name;
    if (bio != null) result.bio = bio;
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'bio')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileRequest clone() =>
      UpdateMyProfileRequest()..mergeFromMessage(this);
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
  static $pb.PbList<UpdateMyProfileRequest> createRepeated() =>
      $pb.PbList<UpdateMyProfileRequest>();
  @$core.pragma('dart2js:noInline')
  static UpdateMyProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMyProfileRequest>(create);
  static UpdateMyProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get bio => $_getSZ(1);
  @$pb.TagNumber(2)
  set bio($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBio() => $_has(1);
  @$pb.TagNumber(2)
  void clearBio() => $_clearField(2);
}

class UpdateMyProfileResponse extends $pb.GeneratedMessage {
  factory UpdateMyProfileResponse({
    User? user,
  }) {
    final result = create();
    if (user != null) result.user = user;
    return result;
  }

  UpdateMyProfileResponse._();

  factory UpdateMyProfileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateMyProfileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMyProfileResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user', subBuilder: User.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileResponse clone() =>
      UpdateMyProfileResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileResponse copyWith(
          void Function(UpdateMyProfileResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateMyProfileResponse))
          as UpdateMyProfileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateMyProfileResponse create() => UpdateMyProfileResponse._();
  @$core.override
  UpdateMyProfileResponse createEmptyInstance() => create();
  static $pb.PbList<UpdateMyProfileResponse> createRepeated() =>
      $pb.PbList<UpdateMyProfileResponse>();
  @$core.pragma('dart2js:noInline')
  static UpdateMyProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMyProfileResponse>(create);
  static UpdateMyProfileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileRequest clone() =>
      GetUserProfileRequest()..mergeFromMessage(this);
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
  static $pb.PbList<GetUserProfileRequest> createRepeated() =>
      $pb.PbList<GetUserProfileRequest>();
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
    User? user,
    $core.bool? isLoginUser,
  }) {
    final result = create();
    if (user != null) result.user = user;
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user', subBuilder: User.create)
    ..aOB(2, _omitFieldNames ? '' : 'isLoginUser')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileResponse clone() =>
      GetUserProfileResponse()..mergeFromMessage(this);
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
  static $pb.PbList<GetUserProfileResponse> createRepeated() =>
      $pb.PbList<GetUserProfileResponse>();
  @$core.pragma('dart2js:noInline')
  static GetUserProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserProfileResponse>(create);
  static GetUserProfileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get isLoginUser => $_getBF(1);
  @$pb.TagNumber(2)
  set isLoginUser($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsLoginUser() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsLoginUser() => $_clearField(2);
}

class CreateMyAvatarUploadRequest extends $pb.GeneratedMessage {
  factory CreateMyAvatarUploadRequest({
    $core.String? filename,
    $core.String? contentType,
    $fixnum.Int64? sizeBytes,
  }) {
    final result = create();
    if (filename != null) result.filename = filename;
    if (contentType != null) result.contentType = contentType;
    if (sizeBytes != null) result.sizeBytes = sizeBytes;
    return result;
  }

  CreateMyAvatarUploadRequest._();

  factory CreateMyAvatarUploadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateMyAvatarUploadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateMyAvatarUploadRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'filename')
    ..aOS(2, _omitFieldNames ? '' : 'contentType')
    ..a<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'sizeBytes', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyAvatarUploadRequest clone() =>
      CreateMyAvatarUploadRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyAvatarUploadRequest copyWith(
          void Function(CreateMyAvatarUploadRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateMyAvatarUploadRequest))
          as CreateMyAvatarUploadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateMyAvatarUploadRequest create() =>
      CreateMyAvatarUploadRequest._();
  @$core.override
  CreateMyAvatarUploadRequest createEmptyInstance() => create();
  static $pb.PbList<CreateMyAvatarUploadRequest> createRepeated() =>
      $pb.PbList<CreateMyAvatarUploadRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateMyAvatarUploadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateMyAvatarUploadRequest>(create);
  static CreateMyAvatarUploadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get filename => $_getSZ(0);
  @$pb.TagNumber(1)
  set filename($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFilename() => $_has(0);
  @$pb.TagNumber(1)
  void clearFilename() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get contentType => $_getSZ(1);
  @$pb.TagNumber(2)
  set contentType($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasContentType() => $_has(1);
  @$pb.TagNumber(2)
  void clearContentType() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get sizeBytes => $_getI64(2);
  @$pb.TagNumber(3)
  set sizeBytes($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSizeBytes() => $_has(2);
  @$pb.TagNumber(3)
  void clearSizeBytes() => $_clearField(3);
}

class CreateMyAvatarUploadResponse extends $pb.GeneratedMessage {
  factory CreateMyAvatarUploadResponse({
    $core.String? presignedPostUrl,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? formFields,
    $core.String? objectKey,
    $0.Timestamp? expiresAt,
    $fixnum.Int64? maxSizeBytes,
    $core.String? allowedContentType,
  }) {
    final result = create();
    if (presignedPostUrl != null) result.presignedPostUrl = presignedPostUrl;
    if (formFields != null) result.formFields.addEntries(formFields);
    if (objectKey != null) result.objectKey = objectKey;
    if (expiresAt != null) result.expiresAt = expiresAt;
    if (maxSizeBytes != null) result.maxSizeBytes = maxSizeBytes;
    if (allowedContentType != null)
      result.allowedContentType = allowedContentType;
    return result;
  }

  CreateMyAvatarUploadResponse._();

  factory CreateMyAvatarUploadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateMyAvatarUploadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateMyAvatarUploadResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'presignedPostUrl')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'formFields',
        entryClassName: 'CreateMyAvatarUploadResponse.FormFieldsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('public.community.v1'))
    ..aOS(3, _omitFieldNames ? '' : 'objectKey')
    ..aOM<$0.Timestamp>(4, _omitFieldNames ? '' : 'expiresAt',
        subBuilder: $0.Timestamp.create)
    ..a<$fixnum.Int64>(
        5, _omitFieldNames ? '' : 'maxSizeBytes', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(6, _omitFieldNames ? '' : 'allowedContentType')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyAvatarUploadResponse clone() =>
      CreateMyAvatarUploadResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMyAvatarUploadResponse copyWith(
          void Function(CreateMyAvatarUploadResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateMyAvatarUploadResponse))
          as CreateMyAvatarUploadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateMyAvatarUploadResponse create() =>
      CreateMyAvatarUploadResponse._();
  @$core.override
  CreateMyAvatarUploadResponse createEmptyInstance() => create();
  static $pb.PbList<CreateMyAvatarUploadResponse> createRepeated() =>
      $pb.PbList<CreateMyAvatarUploadResponse>();
  @$core.pragma('dart2js:noInline')
  static CreateMyAvatarUploadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateMyAvatarUploadResponse>(create);
  static CreateMyAvatarUploadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get presignedPostUrl => $_getSZ(0);
  @$pb.TagNumber(1)
  set presignedPostUrl($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPresignedPostUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearPresignedPostUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get formFields => $_getMap(1);

  @$pb.TagNumber(3)
  $core.String get objectKey => $_getSZ(2);
  @$pb.TagNumber(3)
  set objectKey($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasObjectKey() => $_has(2);
  @$pb.TagNumber(3)
  void clearObjectKey() => $_clearField(3);

  @$pb.TagNumber(4)
  $0.Timestamp get expiresAt => $_getN(3);
  @$pb.TagNumber(4)
  set expiresAt($0.Timestamp value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasExpiresAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpiresAt() => $_clearField(4);
  @$pb.TagNumber(4)
  $0.Timestamp ensureExpiresAt() => $_ensure(3);

  @$pb.TagNumber(5)
  $fixnum.Int64 get maxSizeBytes => $_getI64(4);
  @$pb.TagNumber(5)
  set maxSizeBytes($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMaxSizeBytes() => $_has(4);
  @$pb.TagNumber(5)
  void clearMaxSizeBytes() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get allowedContentType => $_getSZ(5);
  @$pb.TagNumber(6)
  set allowedContentType($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAllowedContentType() => $_has(5);
  @$pb.TagNumber(6)
  void clearAllowedContentType() => $_clearField(6);
}

class FinalizeMyAvatarUploadRequest extends $pb.GeneratedMessage {
  factory FinalizeMyAvatarUploadRequest({
    $core.String? objectKey,
  }) {
    final result = create();
    if (objectKey != null) result.objectKey = objectKey;
    return result;
  }

  FinalizeMyAvatarUploadRequest._();

  factory FinalizeMyAvatarUploadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FinalizeMyAvatarUploadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FinalizeMyAvatarUploadRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'objectKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinalizeMyAvatarUploadRequest clone() =>
      FinalizeMyAvatarUploadRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinalizeMyAvatarUploadRequest copyWith(
          void Function(FinalizeMyAvatarUploadRequest) updates) =>
      super.copyWith(
              (message) => updates(message as FinalizeMyAvatarUploadRequest))
          as FinalizeMyAvatarUploadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FinalizeMyAvatarUploadRequest create() =>
      FinalizeMyAvatarUploadRequest._();
  @$core.override
  FinalizeMyAvatarUploadRequest createEmptyInstance() => create();
  static $pb.PbList<FinalizeMyAvatarUploadRequest> createRepeated() =>
      $pb.PbList<FinalizeMyAvatarUploadRequest>();
  @$core.pragma('dart2js:noInline')
  static FinalizeMyAvatarUploadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FinalizeMyAvatarUploadRequest>(create);
  static FinalizeMyAvatarUploadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get objectKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set objectKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasObjectKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearObjectKey() => $_clearField(1);
}

class FinalizeMyAvatarUploadResponse extends $pb.GeneratedMessage {
  factory FinalizeMyAvatarUploadResponse({
    User? user,
  }) {
    final result = create();
    if (user != null) result.user = user;
    return result;
  }

  FinalizeMyAvatarUploadResponse._();

  factory FinalizeMyAvatarUploadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FinalizeMyAvatarUploadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FinalizeMyAvatarUploadResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user', subBuilder: User.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinalizeMyAvatarUploadResponse clone() =>
      FinalizeMyAvatarUploadResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinalizeMyAvatarUploadResponse copyWith(
          void Function(FinalizeMyAvatarUploadResponse) updates) =>
      super.copyWith(
              (message) => updates(message as FinalizeMyAvatarUploadResponse))
          as FinalizeMyAvatarUploadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FinalizeMyAvatarUploadResponse create() =>
      FinalizeMyAvatarUploadResponse._();
  @$core.override
  FinalizeMyAvatarUploadResponse createEmptyInstance() => create();
  static $pb.PbList<FinalizeMyAvatarUploadResponse> createRepeated() =>
      $pb.PbList<FinalizeMyAvatarUploadResponse>();
  @$core.pragma('dart2js:noInline')
  static FinalizeMyAvatarUploadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FinalizeMyAvatarUploadResponse>(create);
  static FinalizeMyAvatarUploadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class User extends $pb.GeneratedMessage {
  factory User({
    $core.String? userId,
    $core.String? name,
    $core.String? bio,
    $core.String? avatarUrl,
    $1.Organization? organization,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    if (name != null) result.name = name;
    if (bio != null) result.bio = bio;
    if (avatarUrl != null) result.avatarUrl = avatarUrl;
    if (organization != null) result.organization = organization;
    return result;
  }

  User._();

  factory User.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory User.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'User',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.community.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'bio')
    ..aOS(4, _omitFieldNames ? '' : 'avatarUrl')
    ..aOM<$1.Organization>(5, _omitFieldNames ? '' : 'organization',
        subBuilder: $1.Organization.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User clone() => User()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User copyWith(void Function(User) updates) =>
      super.copyWith((message) => updates(message as User)) as User;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static User create() => User._();
  @$core.override
  User createEmptyInstance() => create();
  static $pb.PbList<User> createRepeated() => $pb.PbList<User>();
  @$core.pragma('dart2js:noInline')
  static User getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<User>(create);
  static User? _defaultInstance;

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
  $core.String get avatarUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set avatarUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatarUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatarUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $1.Organization get organization => $_getN(4);
  @$pb.TagNumber(5)
  set organization($1.Organization value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasOrganization() => $_has(4);
  @$pb.TagNumber(5)
  void clearOrganization() => $_clearField(5);
  @$pb.TagNumber(5)
  $1.Organization ensureOrganization() => $_ensure(4);
}

class UserServiceApi {
  final $pb.RpcClient _client;

  UserServiceApi(this._client);

  $async.Future<UpdateMyProfileResponse> updateMyProfile(
          $pb.ClientContext? ctx, UpdateMyProfileRequest request) =>
      _client.invoke<UpdateMyProfileResponse>(ctx, 'UserService',
          'UpdateMyProfile', request, UpdateMyProfileResponse());
  $async.Future<GetUserProfileResponse> getUserProfile(
          $pb.ClientContext? ctx, GetUserProfileRequest request) =>
      _client.invoke<GetUserProfileResponse>(ctx, 'UserService',
          'GetUserProfile', request, GetUserProfileResponse());
  $async.Future<CreateMyAvatarUploadResponse> createMyAvatarUpload(
          $pb.ClientContext? ctx, CreateMyAvatarUploadRequest request) =>
      _client.invoke<CreateMyAvatarUploadResponse>(ctx, 'UserService',
          'CreateMyAvatarUpload', request, CreateMyAvatarUploadResponse());
  $async.Future<FinalizeMyAvatarUploadResponse> finalizeMyAvatarUpload(
          $pb.ClientContext? ctx, FinalizeMyAvatarUploadRequest request) =>
      _client.invoke<FinalizeMyAvatarUploadResponse>(ctx, 'UserService',
          'FinalizeMyAvatarUpload', request, FinalizeMyAvatarUploadResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
